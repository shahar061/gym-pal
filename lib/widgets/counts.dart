import '../models/program.dart';

String count(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';

/// "5 exercises, 16 sets"
String workoutCounts(Workout w) =>
    '${count(w.exercises.length, 'exercise')}, ${count(w.setCount, 'set')}';
