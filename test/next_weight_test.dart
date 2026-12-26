import 'package:flutter_test/flutter_test.dart';
import 'package:gym_pal/models/next_weight.dart';
import 'package:gym_pal/models/session.dart';

void main() {
  /// "82.5 x 6 more" after [times], newest first, each as weight and reps.
  String? next(
    List<(double, List<int>)> times, {
    int min = 6,
    int max = 8,
    String equipment = 'Barbell',
  }) {
    final result = NextWeight.after(
      SessionExercise(
        id: 'e',
        exerciseId: 'e',
        name: 'Lift',
        equipment: equipment,
        sets: 3,
        minReps: min,
        maxReps: max,
        rest: Duration.zero,
      ),
      [
        for (final (kg, reps) in times)
          [
            for (final r in reps)
              LoggedSet(kg: kg, reps: r, at: DateTime(2026)),
          ],
      ],
    );
    return result == null
        ? null
        : '${result.kg} x ${result.reps} ${result.step.name}';
  }

  test('the weight goes up once every set has the most reps', () {
    expect(
      next([
        (80, [8, 8, 8]),
      ]),
      '82.5 x 6 more',
    );
    expect(
      next([
        (80, [10, 9, 8]),
      ]),
      '82.5 x 6 more',
    );
    expect(
      next([
        (28, [8, 8, 8]),
      ], equipment: 'Dumbbells'),
      '29.0 x 6 more',
    );
    expect(
      next([
        (45, [8, 8, 8]),
      ], min: 8),
      '47.5 x 8 more',
    );
    // A set is missing.
    expect(
      next([
        (80, [8, 8]),
      ]),
      '80.0 x 8 same',
    );
  });

  test('until then the reps go up', () {
    expect(
      next([
        (80, [7, 6, 6]),
      ]),
      '80.0 x 7 same',
    );
    expect(
      next([
        (80, [7, 7, 7]),
      ]),
      '80.0 x 8 same',
    );
    expect(
      next([
        (80, [9, 8, 6]),
      ]),
      '80.0 x 8 same',
    );
    expect(
      next([
        (80, [5, 5, 4]),
      ]),
      '80.0 x 5 same',
    );
  });

  test('falling short twice makes it lighter', () {
    expect(
      next([
        (80, [5, 5, 4]),
        (80, [6, 6, 5]),
      ]),
      '70.0 x 6 less',
    );
    // Not when the weight was already changed, or it went well before.
    expect(
      next([
        (80, [5, 5, 4]),
        (90, [5, 5, 5]),
      ]),
      '80.0 x 5 same',
    );
    expect(
      next([
        (80, [5, 5, 4]),
        (80, [6, 6, 6]),
      ]),
      '80.0 x 5 same',
    );
    expect(
      next([
        (10, [5, 5, 5]),
        (10, [5, 5, 5]),
      ], equipment: 'Dumbbells'),
      '9.0 x 6 less',
    );
    // An empty bar can't get lighter.
    expect(
      next([
        (20, [5, 5, 5]),
        (20, [5, 5, 5]),
      ]),
      '20.0 x 6 same',
    );
  });

  test('bodyweight only counts reps', () {
    expect(
      next([
        (0, [8, 8, 8]),
      ]),
      '0.0 x 8 same',
    );
    expect(
      next([
        (0, [6, 6, 6]),
      ]),
      '0.0 x 7 same',
    );
    expect(
      next([
        (0, [4, 4, 4]),
        (0, [4, 4, 4]),
      ]),
      '0.0 x 5 same',
    );
  });

  test('there is nothing to suggest without one weight to go on from', () {
    expect(next([]), isNull);
    final mixed = NextWeight.after(
      const SessionExercise(
        id: 'e',
        exerciseId: 'e',
        name: 'Lift',
        equipment: 'Barbell',
        sets: 2,
        minReps: 8,
        maxReps: 8,
        rest: Duration.zero,
      ),
      [
        [
          for (final kg in [60.0, 80.0])
            LoggedSet(kg: kg, reps: 8, at: DateTime(2026)),
        ],
      ],
    );
    expect(mixed, isNull);
  });
}
