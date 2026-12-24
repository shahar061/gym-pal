import '../models/program.dart';
import '../theme/gym_theme.dart';

/// Shown until people can build their own program in phase 2.
const starterProgram = Program(
  name: 'Push pull legs',
  workouts: [
    Workout(
      name: 'Push',
      color: PlateColor.red,
      exercises: [
        PlannedExercise(
          name: 'Bench press',
          sets: 4,
          reps: 8,
          rest: Duration(minutes: 2, seconds: 30),
        ),
        PlannedExercise(
          name: 'Overhead press',
          sets: 3,
          reps: 8,
          rest: Duration(minutes: 2),
        ),
        PlannedExercise(
          name: 'Incline press',
          sets: 3,
          reps: 10,
          rest: Duration(seconds: 90),
        ),
        PlannedExercise(
          name: 'Lateral raise',
          sets: 3,
          reps: 15,
          rest: Duration(minutes: 1),
        ),
        PlannedExercise(
          name: 'Pushdown',
          sets: 3,
          reps: 12,
          rest: Duration(minutes: 1),
        ),
      ],
    ),
    Workout(
      name: 'Pull',
      color: PlateColor.blue,
      exercises: [
        PlannedExercise(
          name: 'Pull-up',
          sets: 3,
          reps: 8,
          rest: Duration(minutes: 2),
        ),
        PlannedExercise(
          name: 'Barbell row',
          sets: 3,
          reps: 8,
          rest: Duration(minutes: 2),
        ),
        PlannedExercise(
          name: 'Lat pulldown',
          sets: 3,
          reps: 10,
          rest: Duration(seconds: 90),
        ),
        PlannedExercise(
          name: 'Face pull',
          sets: 3,
          reps: 15,
          rest: Duration(minutes: 1),
        ),
        PlannedExercise(
          name: 'Biceps curl',
          sets: 3,
          reps: 12,
          rest: Duration(minutes: 1),
        ),
      ],
    ),
    Workout(
      name: 'Legs',
      color: PlateColor.yellow,
      exercises: [
        PlannedExercise(
          name: 'Back squat',
          sets: 4,
          reps: 6,
          rest: Duration(minutes: 3),
        ),
        PlannedExercise(
          name: 'Romanian deadlift',
          sets: 3,
          reps: 8,
          rest: Duration(minutes: 2),
        ),
        PlannedExercise(
          name: 'Leg press',
          sets: 4,
          reps: 10,
          rest: Duration(minutes: 2),
        ),
        PlannedExercise(
          name: 'Calf raise',
          sets: 3,
          reps: 15,
          rest: Duration(minutes: 1),
        ),
      ],
    ),
  ],
);
