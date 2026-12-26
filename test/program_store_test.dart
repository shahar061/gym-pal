import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/data/database.dart';
import 'package:gym_pal/data/program_controller.dart';
import 'package:gym_pal/data/program_store.dart';
import 'package:gym_pal/models/exercise.dart';
import 'package:gym_pal/models/program.dart';
import 'package:gym_pal/theme/gym_theme.dart';

import 'fakes.dart';

/// Everything about a program that must survive a restart.
String describe(Program? p) => p == null
    ? 'none'
    : [
        p.name,
        for (final w in p.workouts) ...[
          '${w.name} ${w.color.name}',
          for (final e in w.exercises)
            '  ${e.exercise.name} ${e.sets}x${e.minReps}-${e.maxReps} '
                '${e.rest.inSeconds}s',
        ],
      ].join('\n');

void main() {
  late GymDatabase db;
  setUp(() => db = GymDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<ProgramController> open() =>
      ProgramController.load(DatabaseProgramStore(db), builtInExercises);

  test('a program built from scratch is still there after a restart', () async {
    final app = await open();
    expect(app.program, isNull);
    app.createEmptyProgram();
    app.renameProgram('My split');
    final push = app.addWorkout('Push', app.suggestedColor);
    final pull = app.addWorkout('Pull', app.suggestedColor);
    final sled = app.createExercise('Sled drag', Muscle.legs, 'Other');
    app.addExercises(push, [builtInExercises[0], builtInExercises[1], sled]);
    app.addExercises(pull, [builtInExercises[12]]);
    app.moveExercise(push, 2, 0);
    app.updateExercise(
      push,
      app
          .workout(push)!
          .exercises
          .first
          .copyWith(
            sets: 5,
            minReps: 5,
            maxReps: 5,
            rest: const Duration(minutes: 3),
          ),
    );
    app.moveWorkout(1, 0);
    await app.saved;

    final reopened = await open();
    expect(describe(reopened.program), describe(app.program));
    expect(describe(reopened.program), '''
My split
Pull blue
  Pull-up 3x8-12 90s
Push red
  Sled drag 5x5-5 180s
  Bench press 3x8-12 90s
  Dumbbell bench press 3x8-12 90s''');
  });

  test('deleting a program removes all its rows', () async {
    final app = await open();
    app.createStarterProgram();
    await app.saved;
    expect(await db.select(db.plannedExercises).get(), hasLength(14));
    app.deleteProgram();
    await app.saved;
    expect(await db.select(db.workouts).get(), isEmpty);
    expect(await db.select(db.plannedExercises).get(), isEmpty);
    expect((await open()).program, isNull);
  });

  test(
    'switching programs is remembered, and each keeps its workouts',
    () async {
      final app = await open();
      app.createStarterProgram();
      app.createEmptyProgram(name: 'Holiday');
      app.addWorkout('Full body', PlateColor.green);
      expect(
        [for (final p in app.programs) p.name],
        ['Holiday', 'Push pull legs'],
      );
      app.useProgram(app.programs.last.id);
      app.renameProgram('PPL');
      await app.saved;

      final reopened = await open();
      expect([for (final p in reopened.programs) p.name], ['PPL', 'Holiday']);
      expect(reopened.program!.workouts, hasLength(3));

      // Deleting the one in use goes back to the one before it.
      reopened.deleteProgram();
      await reopened.saved;
      expect(describe((await open()).program), 'Holiday\nFull body green');
    },
  );

  test('a phone whose clock went back can still switch', () async {
    final app = await open();
    withClock(Clock.fixed(DateTime(2027)), app.createStarterProgram);
    withClock(Clock.fixed(DateTime(2026)), app.createEmptyProgram);
    await app.saved;
    expect((await open()).program!.name, 'My program');
  });

  test('a renamed or deleted own exercise stays right in workouts', () async {
    final app = await open();
    app.createEmptyProgram();
    final legs = app.addWorkout('Legs', PlateColor.yellow);
    final own = app.createExercise('Sled', Muscle.legs, 'Other');
    app.addExercises(legs, [own]);
    app.updateCustomExercise(own.copyWith(name: 'Sled push', archived: true));
    await app.saved;

    final reopened = await open();
    expect(reopened.workout(legs)!.exercises.single.exercise.name, 'Sled push');
    expect(reopened.pool.any((e) => e.id == own.id), isFalse);
  });

  test('quick changes are merged and the last one wins', () async {
    final store = FakeStore();
    final app = await ProgramController.load(store, builtInExercises);
    app.createEmptyProgram();
    for (var i = 0; i < 50; i++) {
      app.renameProgram('Name $i');
    }
    await app.saved;
    expect(store.programs.values.single.name, 'Name 49');
    expect(store.programSaves, 1);
  });

  test('a failed save is reported and retried with the next change', () async {
    final errors = <Object>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (d) => errors.add(d.exception);
    addTearDown(() => FlutterError.onError = previous);

    final store = FakeStore()..failing = true;
    final app = await ProgramController.load(store, builtInExercises);
    app.createEmptyProgram();
    final own = app.createExercise('Sled', Muscle.legs, 'Other');
    await app.saved;
    expect(app.saveFailed, isTrue);
    expect(errors, hasLength(1));

    store.failing = false;
    app.renameProgram('Second try');
    await app.saved;
    expect(app.saveFailed, isFalse);
    expect(store.programs.values.single.name, 'Second try');
    expect(store.exercises.keys, [own.id]);
  });

  test('new workouts get the least used color', () async {
    final app = await ProgramController.load(FakeStore(), builtInExercises);
    app.createStarterProgram();
    expect(app.suggestedColor, PlateColor.green);
    app.addWorkout('Upper', PlateColor.green);
    expect(app.suggestedColor, PlateColor.red);
  });
}
