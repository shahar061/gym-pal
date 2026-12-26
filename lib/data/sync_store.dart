import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'cloud.dart';
import 'database.dart';
import 'program_store.dart';
import 'record_json.dart';
import 'session_store.dart';

typedef Pending = ({RecordKind kind, String id, int revision});

/// The phone's side of a sync: what to upload, and where to put what comes in.
class SyncStore {
  SyncStore(this._db)
    : _programs = DatabaseProgramStore(_db),
      _sessions = DatabaseSessionStore(_db);

  final GymDatabase _db;
  final DatabaseProgramStore _programs;
  final DatabaseSessionStore _sessions;

  static const _owner = 'account';
  static const _syncedTo = 'syncedTo';
  static const _skipped = 'skippedSignIn';

  /// The account this phone is backed up to, also while signed out.
  Future<String?> owner() => _get(_owner);

  /// The last change of the account that this phone has.
  Future<String?> syncedTo() => _get(_syncedTo);

  Future<bool> skippedSignIn() async => await _get(_skipped) != null;

  Future<void> skipSignIn() => _set(_skipped, 'yes');

  Future<List<Pending>> pending() async => [
    for (final row in await _db.select(_db.pendingUploads).get())
      (kind: row.kind, id: row.id, revision: row.revision),
  ];

  /// The record as it is now, for the account.
  Future<CloudRecord> read(Pending p) async => CloudRecord(
    kind: p.kind,
    id: p.id,
    data: switch (p.kind) {
      RecordKind.program => switch ((await _programs.loadPrograms(const {}))
          .where((program) => program.id == p.id)
          .firstOrNull) {
        null => null,
        final program => programToJson(program),
      },
      RecordKind.exercise => switch ((await _programs.loadCustomExercises())
          .where((e) => e.id == p.id)
          .firstOrNull) {
        null => null,
        final exercise => exerciseToJson(exercise),
      },
      RecordKind.session => switch (await _sessions.loadSession(p.id)) {
        null => null,
        final session => sessionToJson(session),
      },
    },
  );

  /// Forgets that [p] has to be uploaded, unless it has changed since.
  Future<void> uploaded(Pending p) =>
      (_db.delete(_db.pendingUploads)..where(
            (t) =>
                t.kind.equalsValue(p.kind) &
                t.id.equals(p.id) &
                t.revision.equals(p.revision),
          ))
          .go();

  /// The id on this phone of what [record] is about.
  static String localId(CloudRecord record) => switch (record) {
    CloudRecord(
      kind: RecordKind.program,
      id: onlyProgram,
      data: {'id': final String id},
    ) =>
      id,
    _ => record.id,
  };

  /// Saves what came from [owner]'s account. What still has to be uploaded
  /// from this phone is newer, so it stays. Returns whether anything changed.
  Future<bool> apply(String owner, List<CloudRecord> records) =>
      _db.transaction(() async {
        final mine = {for (final p in await pending()) (p.kind, p.id)};
        var changed = false;
        for (final record in records) {
          if (mine.contains((record.kind, localId(record)))) continue;
          try {
            await _write(record);
            changed = true;
          } catch (error, stack) {
            // One that this version can't read must not block the others.
            FlutterError.reportError(
              FlutterErrorDetails(
                exception: error,
                stack: stack,
                library: 'gym_pal',
              ),
            );
          }
        }
        await _set(_owner, owner);
        await _set(_syncedTo, records.lastOrNull?.changedAt);
        return changed;
      });

  Future<void> _write(CloudRecord record) async {
    final data = record.data;
    switch (record.kind) {
      case RecordKind.program:
        data == null
            ? await _programs.eraseProgram(record.id)
            : await _programs.writeProgram(programFromJson(data));
      case RecordKind.exercise:
        // Never deleted, only archived.
        if (data == null) return;
        await _programs.writeCustomExercise(exerciseFromJson(record.id, data));
      case RecordKind.session:
        data == null
            ? await _sessions.eraseSession(record.id)
            : await _sessions.writeSession(sessionFromJson(record.id, data));
    }
  }

  /// Empties the phone.
  Future<void> clear() => _db.transaction(() async {
    for (final table in <TableInfo<Table, dynamic>>[
      _db.programs,
      _db.customExercises,
      _db.sessions,
      _db.pendingUploads,
      _db.settings,
    ]) {
      await _db.delete(table).go();
    }
  });

  Future<String?> _get(String key) async => (await (_db.select(
    _db.settings,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _set(String key, String? value) async {
    if (value == null) return;
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );
  }
}
