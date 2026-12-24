import '../theme/gym_theme.dart';

/// Workouts that run in order, then repeat.
class Program {
  const Program({required this.name, required this.workouts});

  final String name;
  final List<Workout> workouts;
}

class Workout {
  const Workout({
    required this.name,
    required this.color,
    required this.exercises,
  });

  final String name;
  final PlateColor color;
  final List<PlannedExercise> exercises;

  int get setCount => exercises.fold(0, (sum, e) => sum + e.sets);

  /// Rough length: [_workPerSet] of lifting per set, plus the planned rests.
  Duration get estimatedLength => exercises.fold(
    Duration.zero,
    (sum, e) => sum + (_workPerSet + e.rest) * e.sets,
  );

  static const _workPerSet = Duration(minutes: 1);
}

class PlannedExercise {
  const PlannedExercise({
    required this.name,
    required this.sets,
    required this.reps,
    required this.rest,
  });

  final String name;
  final int sets;
  final int reps;
  final Duration rest;
}
