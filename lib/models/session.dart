import '../theme/gym_theme.dart';
import 'program.dart';

/// A standard bar without plates.
const barKg = 20.0;

/// A finished workout, as listed in history.
class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.color,
    required this.start,
    required this.length,
  });

  final String id;
  final String workoutId;
  final String workoutName;
  final PlateColor color;
  final DateTime start;
  final Duration length;
}

/// One time through a workout. It copies the plan it started from, so editing
/// the workout later never changes it.
class Session {
  const Session({
    required this.id,
    required this.workoutId,
    required this.workoutName,
    required this.color,
    required this.start,
    required this.exercises,
    this.end,
    this.currentId,
    this.rest,
  });

  final String id;
  final String workoutId;
  final String workoutName;
  final PlateColor color;
  final DateTime start;

  /// Null while the workout is going on.
  final DateTime? end;
  final List<SessionExercise> exercises;

  /// The exercise being done. Null once every planned set is logged.
  final String? currentId;

  /// The rest going on now.
  final Rest? rest;

  SessionExercise? get current =>
      exercises.where((e) => e.id == currentId).firstOrNull;

  int get loggedCount => exercises.fold(0, (sum, e) => sum + e.logged.length);

  int get plannedCount => exercises.fold(0, (sum, e) => sum + e.sets);

  bool get allDone => exercises.every((e) => e.done);

  DateTime? get lastLoggedAt {
    DateTime? last;
    for (final e in exercises) {
      for (final s in e.logged) {
        if (last == null || s.at.isAfter(last)) last = s.at;
      }
    }
    return last;
  }

  SessionSummary get summary => SessionSummary(
    id: id,
    workoutId: workoutId,
    workoutName: workoutName,
    color: color,
    start: start,
    length: (end ?? start).difference(start),
  );

  Session copyWith({
    DateTime? end,
    List<SessionExercise>? exercises,
    String? Function()? currentId,
    Rest? Function()? rest,
  }) => Session(
    id: id,
    workoutId: workoutId,
    workoutName: workoutName,
    color: color,
    start: start,
    end: end ?? this.end,
    exercises: exercises ?? this.exercises,
    currentId: currentId == null ? this.currentId : currentId(),
    rest: rest == null ? this.rest : rest(),
  );
}

class SessionExercise {
  const SessionExercise({
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.equipment,
    required this.sets,
    required this.minReps,
    required this.maxReps,
    required this.rest,
    this.logged = const [],
  });

  factory SessionExercise.fromPlan(String id, PlannedExercise plan) =>
      SessionExercise(
        id: id,
        exerciseId: plan.exercise.id,
        name: plan.exercise.name,
        equipment: plan.exercise.equipment,
        sets: plan.sets,
        minReps: plan.minReps,
        maxReps: plan.maxReps,
        rest: plan.rest,
      );

  final String id;
  final String exerciseId;
  final String name;
  final String equipment;

  /// How many sets were planned. More can be logged.
  final int sets;
  final int minReps;
  final int maxReps;
  final Duration rest;
  final List<LoggedSet> logged;

  bool get done => logged.length >= sets;

  /// Loaded with plates on a 20 kg bar.
  bool get usesBarbell => equipment == 'Barbell';

  /// How much one tap changes the weight.
  double get weightStep => switch (equipment) {
    'Barbell' || 'EZ bar' || 'Cable' || 'Machine' => 2.5,
    _ => 1,
  };

  SessionExercise withLogged(List<LoggedSet> logged) => SessionExercise(
    id: id,
    exerciseId: exerciseId,
    name: name,
    equipment: equipment,
    sets: sets,
    minReps: minReps,
    maxReps: maxReps,
    rest: rest,
    logged: logged,
  );
}

class LoggedSet {
  const LoggedSet({required this.kg, required this.reps, required this.at});

  static const maxKg = 999.0;
  static const maxReps = 999;

  /// Zero for bodyweight.
  final double kg;
  final int reps;
  final DateTime at;

  /// Heavier wins, then more reps.
  bool beats(LoggedSet other) =>
      kg != other.kg ? kg > other.kg : reps > other.reps;

  static LoggedSet? best(List<LoggedSet> sets) =>
      sets.isEmpty ? null : sets.reduce((a, b) => b.beats(a) ? b : a);
}

/// The sets of one exercise in one finished workout.
class ExerciseLog {
  const ExerciseLog({
    required this.sessionId,
    required this.workoutName,
    required this.color,
    required this.start,
    required this.sets,
  });

  final String sessionId;
  final String workoutName;
  final PlateColor color;

  /// When the workout started.
  final DateTime start;

  /// Never empty.
  final List<LoggedSet> sets;

  LoggedSet get best => LoggedSet.best(sets)!;
}

/// Every time an exercise was done.
class ExerciseHistory {
  const ExerciseHistory({
    required this.exerciseId,
    required this.name,
    required this.logs,
  });

  final String exerciseId;

  /// What it was called the last time.
  final String name;

  /// Newest first and never empty.
  final List<ExerciseLog> logs;

  /// The first time the best set was lifted.
  ExerciseLog get best => logs.reversed.reduce(
    (best, log) => log.best.beats(best.best) ? log : best,
  );

  /// Only the logs since [from], but always the newest one.
  ExerciseHistory since(DateTime from) => ExerciseHistory(
    exerciseId: exerciseId,
    name: name,
    logs: [
      logs.first,
      ...logs.skip(1).where((log) => !log.start.isBefore(from)),
    ],
  );

  /// Without any weight, only reps can go up.
  bool get bodyweight => logs.every((log) => log.best.kg == 0);
}

/// A rest measured against the clock, so it keeps running while the app is
/// closed.
class Rest {
  const Rest({required this.end, required this.total});

  final DateTime end;

  /// The full rest, including any time added.
  final Duration total;

  Duration left(DateTime now) {
    final left = end.difference(now);
    if (left.isNegative) return Duration.zero;
    return left > total ? total : left;
  }
}
