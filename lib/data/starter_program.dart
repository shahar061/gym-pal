import 'package:uuid/uuid.dart';

import '../models/exercise.dart';
import '../models/program.dart';
import '../theme/gym_theme.dart';

/// Push, pull, legs, built from the exercises in [byId].
Program starterProgram(Map<String, Exercise> byId) {
  const uuid = Uuid();
  PlannedExercise plan(
    String id,
    int sets,
    int minReps,
    int maxReps,
    int restSeconds,
  ) => PlannedExercise(
    id: uuid.v4(),
    exercise: byId[id]!,
    sets: sets,
    minReps: minReps,
    maxReps: maxReps,
    rest: Duration(seconds: restSeconds),
  );
  Workout workout(
    String name,
    PlateColor color,
    List<PlannedExercise> exercises,
  ) => Workout(id: uuid.v4(), name: name, color: color, exercises: exercises);

  return Program(
    id: uuid.v4(),
    name: 'Push pull legs',
    workouts: [
      workout('Push', PlateColor.red, [
        plan('Barbell_Bench_Press_-_Medium_Grip', 4, 6, 8, 150),
        plan('Barbell_Shoulder_Press', 3, 8, 8, 120),
        plan('Incline_Dumbbell_Press', 3, 10, 10, 90),
        plan('Side_Lateral_Raise', 3, 15, 15, 60),
        plan('Triceps_Pushdown', 3, 12, 12, 60),
      ]),
      workout('Pull', PlateColor.blue, [
        plan('Pullups', 3, 6, 10, 120),
        plan('Bent_Over_Barbell_Row', 3, 8, 8, 120),
        plan('Wide-Grip_Lat_Pulldown', 3, 10, 10, 90),
        plan('Face_Pull', 3, 15, 15, 60),
        plan('Dumbbell_Bicep_Curl', 3, 12, 12, 60),
      ]),
      workout('Legs', PlateColor.yellow, [
        plan('Barbell_Squat', 4, 6, 8, 180),
        plan('Romanian_Deadlift', 3, 8, 8, 120),
        plan('Leg_Press', 4, 10, 10, 120),
        plan('Standing_Calf_Raises', 3, 15, 15, 60),
      ]),
    ],
  );
}
