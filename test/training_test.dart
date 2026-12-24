import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/models/exercise.dart';
import 'package:gym_pal/models/training.dart';
import 'package:gym_pal/theme/gym_theme.dart';
import 'package:gym_pal/widgets/body_shapes.dart';
import 'package:gym_pal/widgets/counts.dart';

import 'fakes.dart';

void main() {
  Exercise named(String name) =>
      builtInExercises.firstWhere((e) => e.name == name);
  ExerciseSets done(String name, int sets, [PlateColor c = PlateColor.red]) =>
      (exercise: named(name), sets: sets, color: c);

  test('every built-in exercise has a main muscle, and none helps itself', () {
    for (final e in builtInExercises) {
      expect(e.main, isNotEmpty, reason: e.name);
      expect(e.main.toSet().intersection(e.helping.toSet()), isEmpty);
    }
  });

  test('every muscle is on the figure', () {
    expect({
      for (final (m, _) in [...frontMuscles, ...backMuscles]) m,
    }, BodyMuscle.values.toSet());
  });

  test('sets count for main muscles, helping ones are only marked', () {
    final work = musclesTrained([
      done('Bench press', 4),
      done('Lateral raise', 3),
      done('Back squat', 0),
    ]);
    expect(work.keys, [
      BodyMuscle.chest,
      BodyMuscle.shoulders,
      BodyMuscle.triceps,
    ]);
    expect(work[BodyMuscle.chest]!.sets, 4);
    expect(work[BodyMuscle.shoulders]!.sets, 3);
    expect(work[BodyMuscle.triceps]!.helpedOnly, isTrue);
    expect(musclesMissed(work), contains(BodyMuscle.quads));
    expect(musclesMissed(work), isNot(contains(BodyMuscle.triceps)));
    expect(musclesMissed(work), isNot(contains(BodyMuscle.neck)));
  });

  test('a muscle wears the color that trained it most', () {
    final work = musclesTrained([
      done('Face pull', 3, PlateColor.blue),
      done('Overhead press', 3),
      done('Lateral raise', 1),
    ]);
    expect(work[BodyMuscle.shoulders]!.sets, 7);
    expect(work[BodyMuscle.shoulders]!.color, PlateColor.red);
  });

  test('your own exercise trains the whole part of the body it is for', () {
    const sled = Exercise(
      id: 'sled',
      name: 'Sled',
      muscle: Muscle.legs,
      equipment: 'Other',
      custom: true,
    );
    expect(sled.main, [
      BodyMuscle.quads,
      BodyMuscle.hamstrings,
      BodyMuscle.glutes,
      BodyMuscle.calves,
    ]);
    expect(sled.copyWith(muscle: Muscle.core).main, [BodyMuscle.abs]);
  });

  test('muscles read as a sentence', () {
    expect(muscleList([BodyMuscle.abs]), 'abs');
    expect(
      muscleList([
        BodyMuscle.glutes,
        BodyMuscle.lats,
        BodyMuscle.lowerBack,
      ], sentence: true),
      'Lats, lower back and glutes',
    );
  });
}
