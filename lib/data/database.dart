import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/exercise.dart';
import '../theme/gym_theme.dart';

part 'database.g.dart';

@DataClassName('ProgramRow')
class Programs extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WorkoutRow')
class Workouts extends Table {
  TextColumn get id => text()();
  TextColumn get programId =>
      text().references(Programs, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  TextColumn get color => textEnum<PlateColor>()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlannedExerciseRow')
class PlannedExercises extends Table {
  TextColumn get id => text()();
  TextColumn get workoutId =>
      text().references(Workouts, #id, onDelete: KeyAction.cascade)();

  /// A built-in exercise's id, or one from [CustomExercises].
  TextColumn get exerciseId => text()();
  IntColumn get position => integer()();
  IntColumn get sets => integer()();
  IntColumn get minReps => integer()();
  IntColumn get maxReps => integer()();
  IntColumn get restSeconds => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CustomExerciseRow')
class CustomExercises extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get muscle => textEnum<Muscle>()();
  TextColumn get equipment => text()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A workout being done or finished. It has no link to [Workouts], so history
/// survives when a workout is edited or deleted.
@DataClassName('SessionRow')
@TableIndex(name: 'sessions_started_at', columns: {#startedAt})
class Sessions extends Table {
  TextColumn get id => text()();
  TextColumn get workoutId => text()();
  TextColumn get workoutName => text()();
  TextColumn get color => textEnum<PlateColor>()();
  DateTimeColumn get startedAt => dateTime()();

  /// Null while the workout is going on.
  DateTimeColumn get endedAt => dateTime().nullable()();

  /// The [SessionExercises] row being done.
  TextColumn get currentId => text().nullable()();

  /// The rest going on, in milliseconds since 1970 and seconds.
  IntColumn get restEndsAt => integer().nullable()();
  IntColumn get restSeconds => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SessionExerciseRow')
@TableIndex(name: 'session_exercises_exercise', columns: {#exerciseId})
@TableIndex(name: 'session_exercises_session', columns: {#sessionId})
class SessionExercises extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(Sessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text()();
  TextColumn get name => text()();
  TextColumn get equipment => text()();
  IntColumn get position => integer()();
  IntColumn get sets => integer()();
  IntColumn get minReps => integer()();
  IntColumn get maxReps => integer()();
  IntColumn get restSeconds => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LoggedSetRow')
class LoggedSets extends Table {
  TextColumn get sessionExerciseId =>
      text().references(SessionExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  RealColumn get kg => real()();
  IntColumn get reps => integer()();
  DateTimeColumn get loggedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {sessionExerciseId, position};
}

@DriftDatabase(
  tables: [
    Programs,
    Workouts,
    PlannedExercises,
    CustomExercises,
    Sessions,
    SessionExercises,
    LoggedSets,
  ],
)
class GymDatabase extends _$GymDatabase {
  GymDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'gym_pal'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(sessions);
        await m.createTable(sessionExercises);
        await m.createTable(loggedSets);
        await m.createIndex(sessionsStartedAt);
        await m.createIndex(sessionExercisesExercise);
        await m.createIndex(sessionExercisesSession);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
