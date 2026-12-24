import '../models/program.dart';

String count(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';

/// "5 exercises, 16 sets"
String workoutCounts(Workout w) => w.exercises.isEmpty
    ? 'No exercises yet'
    : '${count(w.exercises.length, 'exercise')}, ${count(w.setCount, 'set')}';

/// "3 sets of 8 to 12, rest 1:30"
String planSummary(PlannedExercise e) {
  final reps = e.minReps == e.maxReps
      ? '${e.maxReps}'
      : '${e.minReps} to ${e.maxReps}';
  final rest = e.rest == Duration.zero
      ? 'no rest'
      : 'rest ${clockTime(e.rest)}';
  return '${count(e.sets, 'set')} of $reps, $rest';
}

/// "2:30"
String clockTime(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
