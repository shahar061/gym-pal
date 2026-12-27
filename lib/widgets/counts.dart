import '../models/exercise.dart';
import '../models/program.dart';
import '../models/session.dart';

String count(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';

/// "5 exercises, 16 sets"
String workoutCounts(Workout w) => w.exercises.isEmpty
    ? 'No exercises yet'
    : '${count(w.exercises.length, 'exercise')}, ${count(w.setCount, 'set')}';

/// "traps, lats and biceps", from the top of the body down. Starts with a
/// capital as a [sentence].
String muscleList(Iterable<BodyMuscle> muscles, {bool sentence = false}) {
  final names = [
    for (final m in BodyMuscle.values)
      if (muscles.contains(m)) m.label.toLowerCase(),
  ];
  if (names.isEmpty) return '';
  final text = names.length == 1
      ? names.single
      : '${names.take(names.length - 1).join(', ')} and ${names.last}';
  return sentence ? text[0].toUpperCase() + text.substring(1) : text;
}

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

/// "82.5"
String kgText(double kg) =>
    kg.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

/// "82.5 kg × 8", or "8 reps" without weight.
String shortSetText(LoggedSet set) =>
    set.kg == 0 ? count(set.reps, 'rep') : '${kgText(set.kg)} kg × ${set.reps}';

/// "82.5 kg × 7, 6, 6", or each set when their weights differ.
String setsText(List<LoggedSet> sets) {
  final kg = sets.first.kg;
  if (sets.any((s) => s.kg != kg)) return sets.map(shortSetText).join(', ');
  final reps = sets.map((s) => s.reps).join(', ');
  return kg == 0 ? '$reps reps' : '${kgText(kg)} kg × $reps';
}

/// "82.5 kg for 8 reps", or "8 reps" without weight.
String setText(double kg, int reps) =>
    kg == 0 ? count(reps, 'rep') : '${kgText(kg)} kg for ${count(reps, 'rep')}';
