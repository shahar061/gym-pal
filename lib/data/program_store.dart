import 'package:drift/drift.dart';

import '../models/exercise.dart';
import '../models/program.dart';
import 'cloud.dart';
import 'database.dart';

/// Where the program and the user's own exercises are kept.
abstract interface class ProgramStore {
  Future<List<Exercise>> loadCustomExercises();

  /// The saved program, with exercises looked up in [exercises] by id.
  Future<Program?> loadProgram(Map<String, Exercise> exercises);

  /// Replaces the saved program. Null deletes it.
  Future<void> saveProgram(Program? program);

  Future<void> saveCustomExercise(Exercise exercise);
}

class DatabaseProgramStore implements ProgramStore {
  DatabaseProgramStore(this._db);

  final GymDatabase _db;

  @override
  Future<List<Exercise>> loadCustomExercises() async => [
    for (final row in await (_db.select(
      _db.customExercises,
    )..orderBy([(t) => OrderingTerm(expression: t.name)])).get())
      Exercise(
        id: row.id,
        name: row.name,
        muscle: row.muscle,
        equipment: row.equipment,
        custom: true,
        archived: row.archived,
      ),
  ];

  @override
  Future<Program?> loadProgram(Map<String, Exercise> exercises) async {
    final program = await (_db.select(
      _db.programs,
    )..limit(1)).getSingleOrNull();
    if (program == null) return null;
    final workouts =
        await (_db.select(_db.workouts)
              ..where((t) => t.programId.equals(program.id))
              ..orderBy([(t) => OrderingTerm(expression: t.position)]))
            .get();
    final planned = await (_db.select(
      _db.plannedExercises,
    )..orderBy([(t) => OrderingTerm(expression: t.position)])).get();
    return Program(
      id: program.id,
      name: program.name,
      workouts: [
        for (final w in workouts)
          Workout(
            id: w.id,
            name: w.name,
            color: w.color,
            exercises: [
              for (final p in planned)
                if (p.workoutId == w.id)
                  PlannedExercise(
                    id: p.id,
                    exercise:
                        exercises[p.exerciseId] ??
                        _missingExercise(p.exerciseId),
                    sets: p.sets,
                    minReps: p.minReps,
                    maxReps: p.maxReps,
                    rest: Duration(seconds: p.restSeconds),
                  ),
            ],
          ),
      ],
    );
  }

  /// Keeps the slot in the workout if an update ever drops an exercise.
  static Exercise _missingExercise(String id) => Exercise(
    id: id,
    name: 'Unknown exercise',
    muscle: Muscle.core,
    equipment: 'Other',
    archived: true,
  );

  @override
  Future<void> saveProgram(Program? program) => _db.transaction(() async {
    await writeProgram(program);
    await _db.markPending(RecordKind.program, currentProgram);
  });

  /// Saves without asking for an upload.
  Future<void> writeProgram(Program? program) => _db.transaction(() async {
    // A program is a few dozen rows, so rewriting it all is cheap, and one
    // transaction means a crash can't leave half of it behind.
    await _db.delete(_db.programs).go();
    if (program == null) return;
    await _db
        .into(_db.programs)
        .insert(ProgramsCompanion.insert(id: program.id, name: program.name));
    await _db.batch((batch) {
      batch.insertAll(_db.workouts, [
        for (final (i, w) in program.workouts.indexed)
          WorkoutsCompanion.insert(
            id: w.id,
            programId: program.id,
            position: i,
            name: w.name,
            color: w.color,
          ),
      ]);
      batch.insertAll(_db.plannedExercises, [
        for (final w in program.workouts)
          for (final (i, e) in w.exercises.indexed)
            PlannedExercisesCompanion.insert(
              id: e.id,
              workoutId: w.id,
              exerciseId: e.exercise.id,
              position: i,
              sets: e.sets,
              minReps: e.minReps,
              maxReps: e.maxReps,
              restSeconds: e.rest.inSeconds,
            ),
      ]);
    });
  });

  @override
  Future<void> saveCustomExercise(Exercise exercise) =>
      _db.transaction(() async {
        await writeCustomExercise(exercise);
        await _db.markPending(RecordKind.exercise, exercise.id);
      });

  /// Saves without asking for an upload.
  Future<void> writeCustomExercise(Exercise exercise) => _db
      .into(_db.customExercises)
      .insertOnConflictUpdate(
        CustomExercisesCompanion.insert(
          id: exercise.id,
          name: exercise.name,
          muscle: exercise.muscle,
          equipment: exercise.equipment,
          archived: Value(exercise.archived),
        ),
      );
}
