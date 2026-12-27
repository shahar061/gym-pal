import 'package:drift/drift.dart';

import '../models/session.dart';
import 'cloud.dart';
import 'database.dart';

/// Where workouts being done and finished ones are kept.
abstract interface class SessionStore {
  /// The workout that was going on when the app closed.
  Future<Session?> loadActive();

  /// Finished workouts, newest first.
  Future<List<SessionSummary>> loadSummaries();

  /// The sets from the last two finished workouts with each exercise, newest
  /// first, by exercise id. Exercises never logged are left out.
  Future<Map<String, List<List<LoggedSet>>>> recentSets(
    Set<String> exerciseIds,
  );

  Future<Session?> loadSession(String id);

  /// Every exercise with a set in a finished workout, the last done first.
  Future<List<ExerciseHistory>> loadExercises();

  Future<void> saveSession(Session session);

  Future<void> deleteSession(String id);
}

class DatabaseSessionStore implements SessionStore {
  DatabaseSessionStore(this._db);

  final GymDatabase _db;

  @override
  Future<Session?> loadActive() async {
    final row =
        await (_db.select(_db.sessions)
              ..where((t) => t.endedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _read(row);
  }

  @override
  Future<Session?> loadSession(String id) async {
    final row = await (_db.select(
      _db.sessions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _read(row);
  }

  Future<Session> _read(SessionRow row) async {
    final exercises =
        await (_db.select(_db.sessionExercises)
              ..where((t) => t.sessionId.equals(row.id))
              ..orderBy([(t) => OrderingTerm(expression: t.position)]))
            .get();
    final sets = {for (final e in exercises) e.id: await _setsOf(e.id)};
    final (restEndsAt, restSeconds) = (row.restEndsAt, row.restSeconds);
    return Session(
      id: row.id,
      workoutId: row.workoutId,
      workoutName: row.workoutName,
      color: row.color,
      start: row.startedAt,
      end: row.endedAt,
      currentId: row.currentId,
      rest: restEndsAt == null || restSeconds == null
          ? null
          : Rest(
              end: DateTime.fromMillisecondsSinceEpoch(restEndsAt),
              total: Duration(seconds: restSeconds),
            ),
      exercises: [
        for (final e in exercises)
          SessionExercise(
            id: e.id,
            exerciseId: e.exerciseId,
            name: e.name,
            equipment: e.equipment,
            sets: e.sets,
            minReps: e.minReps,
            maxReps: e.maxReps,
            rest: Duration(seconds: e.restSeconds),
            logged: sets[e.id]!,
          ),
      ],
    );
  }

  Future<List<LoggedSet>> _setsOf(String sessionExerciseId) async => [
    for (final s
        in await (_db.select(_db.loggedSets)
              ..where((t) => t.sessionExerciseId.equals(sessionExerciseId))
              ..orderBy([(t) => OrderingTerm(expression: t.position)]))
            .get())
      LoggedSet(kg: s.kg, reps: s.reps, at: s.loggedAt),
  ];

  @override
  Future<List<SessionSummary>> loadSummaries() async => [
    for (final row
        in await (_db.select(_db.sessions)
              ..where((t) => t.endedAt.isNotNull())
              ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
            .get())
      SessionSummary(
        id: row.id,
        workoutId: row.workoutId,
        workoutName: row.workoutName,
        color: row.color,
        start: row.startedAt,
        length: row.endedAt!.difference(row.startedAt),
      ),
  ];

  @override
  Future<Map<String, List<List<LoggedSet>>>> recentSets(
    Set<String> exerciseIds,
  ) async {
    final found = <String, List<List<LoggedSet>>>{};
    for (final id in exerciseIds) {
      final e = _db.sessionExercises;
      final rows =
          await (_db.select(e).join([
                  innerJoin(
                    _db.sessions,
                    _db.sessions.id.equalsExp(e.sessionId),
                  ),
                ])
                ..where(
                  e.exerciseId.equals(id) &
                      _db.sessions.endedAt.isNotNull() &
                      existsQuery(
                        _db.select(_db.loggedSets)
                          ..where((s) => s.sessionExerciseId.equalsExp(e.id)),
                      ),
                )
                ..orderBy([
                  OrderingTerm.desc(_db.sessions.startedAt),
                  OrderingTerm(expression: e.position),
                ])
                // More than two, as a workout can have an exercise twice.
                ..limit(6))
              .get();
      final bySession = <String, String>{};
      for (final row in rows) {
        final exercise = row.readTable(e);
        bySession.putIfAbsent(exercise.sessionId, () => exercise.id);
      }
      if (bySession.isEmpty) continue;
      found[id] = [
        for (final rowId in bySession.values.take(2)) await _setsOf(rowId),
      ];
    }
    return found;
  }

  @override
  Future<List<ExerciseHistory>> loadExercises() async {
    final (s, e, l) = (_db.sessions, _db.sessionExercises, _db.loggedSets);
    final rows =
        await (_db.select(l).join([
                innerJoin(e, e.id.equalsExp(l.sessionExerciseId)),
                innerJoin(s, s.id.equalsExp(e.sessionId)),
              ])
              ..where(s.endedAt.isNotNull())
              ..orderBy([
                OrderingTerm.desc(s.startedAt),
                OrderingTerm(expression: s.id),
                OrderingTerm(expression: e.position),
                OrderingTerm(expression: l.position),
              ]))
            .get();
    final names = <String, String>{};
    // By exercise and then by workout. Both keep the order of the rows.
    final logs = <String, Map<String, ExerciseLog>>{};
    for (final row in rows) {
      final session = row.readTable(s);
      final exercise = row.readTable(e);
      final set = row.readTable(l);
      names.putIfAbsent(exercise.exerciseId, () => exercise.name);
      (logs[exercise.exerciseId] ??= {})
          .putIfAbsent(
            session.id,
            () => ExerciseLog(
              sessionId: session.id,
              workoutName: session.workoutName,
              color: session.color,
              start: session.startedAt,
              sets: [],
            ),
          )
          .sets
          .add(LoggedSet(kg: set.kg, reps: set.reps, at: set.loggedAt));
    }
    return [
      for (final MapEntry(key: id, value: byWorkout) in logs.entries)
        ExerciseHistory(
          exerciseId: id,
          name: names[id]!,
          logs: [...byWorkout.values],
        ),
    ];
  }

  @override
  Future<void> saveSession(Session session) => _db.transaction(() async {
    await writeSession(session);
    // A workout going on stays on this phone until it is finished.
    if (session.end != null) {
      await _db.markPending(RecordKind.session, session.id);
    }
  });

  /// Saves without asking for an upload.
  Future<void> writeSession(Session session) => _db.transaction(() async {
    // One workout is a few dozen rows, so it is rewritten whole. The
    // transaction means a crash keeps either the old version or the new one.
    await eraseSession(session.id);
    await _db
        .into(_db.sessions)
        .insert(
          SessionsCompanion.insert(
            id: session.id,
            workoutId: session.workoutId,
            workoutName: session.workoutName,
            color: session.color,
            startedAt: session.start,
            endedAt: Value(session.end),
            currentId: Value(session.currentId),
            restEndsAt: Value(session.rest?.end.millisecondsSinceEpoch),
            restSeconds: Value(session.rest?.total.inSeconds),
          ),
        );
    await _db.batch((batch) {
      batch.insertAll(_db.sessionExercises, [
        for (final (i, e) in session.exercises.indexed)
          SessionExercisesCompanion.insert(
            id: e.id,
            sessionId: session.id,
            exerciseId: e.exerciseId,
            name: e.name,
            equipment: e.equipment,
            position: i,
            sets: e.sets,
            minReps: e.minReps,
            maxReps: e.maxReps,
            restSeconds: e.rest.inSeconds,
          ),
      ]);
      batch.insertAll(_db.loggedSets, [
        for (final e in session.exercises)
          for (final (i, s) in e.logged.indexed)
            LoggedSetsCompanion.insert(
              sessionExerciseId: e.id,
              position: i,
              kg: s.kg,
              reps: s.reps,
              loggedAt: s.at,
            ),
      ]);
    });
  });

  @override
  Future<void> deleteSession(String id) => _db.transaction(() async {
    final finished = await (_db.select(
      _db.sessions,
    )..where((t) => t.id.equals(id) & t.endedAt.isNotNull())).getSingleOrNull();
    await eraseSession(id);
    // The account may have it, and so may other phones.
    if (finished != null) await _db.markPending(RecordKind.session, id);
  });

  /// Deletes without telling the account.
  Future<void> eraseSession(String id) =>
      (_db.delete(_db.sessions)..where((t) => t.id.equals(id))).go();
}
