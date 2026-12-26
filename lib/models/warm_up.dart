import 'session.dart';

/// One lighter set before the real ones.
typedef WarmUpSet = ({double kg, int reps});

/// The warm-up sets before lifting [kg] on a barbell: the empty bar, then
/// about half and three quarters of the weight. Light lifts get fewer, and an
/// empty bar gets none.
List<WarmUpSet> warmUpFor(double kg) {
  final sets = <WarmUpSet>[];
  void add(double warmUpKg, int reps) {
    // Every step has to be worth loading the bar for.
    if (kg - warmUpKg < _smallestJump) return;
    final before = sets.lastOrNull;
    if (before != null && warmUpKg - before.kg < _smallestJump) return;
    sets.add((kg: warmUpKg, reps: reps));
  }

  add(barKg, 10);
  if (sets.isEmpty) return sets;
  add(_quickToLoad(kg / 2), 5);
  add(_quickToLoad(kg * 3 / 4), 3);
  return sets;
}

const _smallestJump = 10.0;

/// Tens only need one or two plates on each side for most lifts.
double _quickToLoad(double kg) => (kg / 10).round() * 10;
