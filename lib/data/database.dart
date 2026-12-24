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

@DriftDatabase(tables: [Programs, Workouts, PlannedExercises, CustomExercises])
class GymDatabase extends _$GymDatabase {
  GymDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'gym_pal'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
