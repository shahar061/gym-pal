import '../theme/gym_theme.dart';
import 'exercise.dart';

/// Workouts that run in order, then repeat.
class Program {
  const Program({
    required this.id,
    required this.name,
    required this.workouts,
    this.usedAt,
  });

  final String id;
  final String name;
  final List<Workout> workouts;

  /// When it was made or switched to. The latest one is the program in use.
  final DateTime? usedAt;

  Program copyWith({String? name, List<Workout>? workouts, DateTime? usedAt}) =>
      Program(
        id: id,
        name: name ?? this.name,
        workouts: workouts ?? this.workouts,
        usedAt: usedAt ?? this.usedAt,
      );
}

class Workout {
  const Workout({
    required this.id,
    required this.name,
    required this.color,
    this.exercises = const [],
  });

  final String id;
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

  Workout copyWith({
    String? name,
    PlateColor? color,
    List<PlannedExercise>? exercises,
  }) => Workout(
    id: id,
    name: name ?? this.name,
    color: color ?? this.color,
    exercises: exercises ?? this.exercises,
  );
}

class PlannedExercise {
  const PlannedExercise({
    required this.id,
    required this.exercise,
    this.sets = 3,
    this.minReps = 8,
    this.maxReps = 12,
    this.rest = const Duration(seconds: 90),
  }) : assert(minReps <= maxReps);

  static const maxSets = 20;
  static const repLimit = 100;
  static const maxRest = Duration(minutes: 10);

  final String id;
  final Exercise exercise;
  final int sets;
  final int minReps;
  final int maxReps;
  final Duration rest;

  PlannedExercise copyWith({
    Exercise? exercise,
    int? sets,
    int? minReps,
    int? maxReps,
    Duration? rest,
  }) => PlannedExercise(
    id: id,
    exercise: exercise ?? this.exercise,
    sets: sets ?? this.sets,
    minReps: minReps ?? this.minReps,
    maxReps: maxReps ?? this.maxReps,
    rest: rest ?? this.rest,
  );
}
