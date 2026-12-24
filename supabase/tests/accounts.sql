-- Checks who can see what. Runs on a plain, empty Postgres database:
--   psql -v ON_ERROR_STOP=1 -f supabase/tests/accounts.sql
-- The first part stands in for what Supabase provides.
create role anon;
create role authenticated;
create schema auth;
create table auth.users (id uuid primary key);
create function auth.uid() returns uuid language sql stable as
  $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
grant usage on schema auth, public to anon, authenticated;
grant execute on function auth.uid() to anon, authenticated;

\ir ../migrations/20261224000000_accounts.sql

insert into auth.users values
  ('00000000-0000-0000-0000-00000000000a'),
  ('00000000-0000-0000-0000-00000000000b');

set role authenticated;
set request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000a';
insert into public.records (kind, id, data, changed_at)
  values ('program', 'current', '{"name": "A"}', '2000-01-01');

do $$ begin
  assert (select changed_at > now() - interval '1 minute' from public.records),
    'the server sets the time';
end $$;

set request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000b';
do $$ begin
  assert (select count(*) = 0 from public.records), 'B must not see A';
  update public.records set data = null;
  assert not found, 'B must not change A';
  begin
    insert into public.records (user_id, kind, id)
      values ('00000000-0000-0000-0000-00000000000a', 'session', 'x');
    raise 'B wrote as A';
  exception when insufficient_privilege then null;
  end;
end $$;
insert into public.records (kind, id, data)
  values ('program', 'current', '{"name": "B"}');

set role anon;
set request.jwt.claim.sub = '';
do $$ begin
  begin
    perform * from public.records;
    raise 'signed out users can read';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.delete_account();
    raise 'signed out users can delete';
  exception when insufficient_privilege then null;
  end;
end $$;

set role authenticated;
set request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000a';
select public.delete_account();

reset role;
do $$ begin
  assert (select array_agg(data ->> 'name') = '{B}' from public.records),
    'deleting A removes only A';
  assert (select count(*) = 1 from auth.users), 'A is gone';
end $$;
select 'passed' as accounts;
