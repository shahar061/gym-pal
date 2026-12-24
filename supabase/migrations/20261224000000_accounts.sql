-- One row per program, own exercise or finished workout. The app reads and
-- writes each of them whole, so a row is never half of a workout.
create table public.records (
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  kind text not null check (kind in ('program', 'exercise', 'session')),
  id text not null check (length(id) <= 100),
  -- Null once deleted, so that other phones delete it too.
  data jsonb check (pg_column_size(data) <= 262144),
  -- Set here and not by the phone, whose clock can be wrong.
  changed_at timestamptz not null default clock_timestamp(),
  primary key (user_id, kind, id)
);

create index records_changed on public.records (user_id, changed_at, kind, id);

create function public.touch_record() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.changed_at := clock_timestamp();
  return new;
end $$;

create trigger touch_record before insert or update on public.records
  for each row execute function public.touch_record();

alter table public.records enable row level security;

create policy "Only your own records" on public.records
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

revoke all on public.records from anon, authenticated;
grant select, insert, update on public.records to authenticated;

-- Deletes the account that calls it. Its records go with it.
create function public.delete_account() returns void
language sql security definer set search_path = '' as $$
  delete from auth.users where id = (select auth.uid());
$$;

revoke all on function public.delete_account() from public, anon;
grant execute on function public.delete_account() to authenticated;
