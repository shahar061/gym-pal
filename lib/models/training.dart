import '../theme/gym_theme.dart';
import 'exercise.dart';

/// Sets of one exercise, done in a workout of [color].
typedef ExerciseSets = ({Exercise exercise, int sets, PlateColor color});

/// How much one muscle was trained.
class MuscleWork {
  const MuscleWork({required this.sets, required this.color});

  /// Sets of exercises that are mainly for this muscle. Zero when it only
  /// helped.
  final int sets;

  /// The workout color that trained it most.
  final PlateColor color;

  bool get helpedOnly => sets == 0;
}

/// Adds up which muscles were trained, the most sets first.
Map<BodyMuscle, MuscleWork> musclesTrained(Iterable<ExerciseSets> done) {
  final main = <BodyMuscle, Map<PlateColor, int>>{};
  final helping = <BodyMuscle, Map<PlateColor, int>>{};
  void add(
    Map<BodyMuscle, Map<PlateColor, int>> to,
    List<BodyMuscle> muscles,
    ExerciseSets e,
  ) {
    for (final m in muscles) {
      (to[m] ??= {}).update(e.color, (n) => n + e.sets, ifAbsent: () => e.sets);
    }
  }

  for (final e in done) {
    if (e.sets == 0) continue;
    add(main, e.exercise.main, e);
    add(helping, e.exercise.helping, e);
  }

  PlateColor most(Map<PlateColor, int> sets) =>
      sets.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  final work = {
    for (final MapEntry(key: m, value: sets) in main.entries)
      m: MuscleWork(
        sets: sets.values.reduce((a, b) => a + b),
        color: most(sets),
      ),
    for (final MapEntry(key: m, value: sets) in helping.entries)
      if (!main.containsKey(m)) m: MuscleWork(sets: 0, color: most(sets)),
  };
  // By name of the muscle when equal, because sorting may shuffle ties.
  final order = work.keys.toList()
    ..sort((a, b) {
      final bySets = work[b]!.sets.compareTo(work[a]!.sets);
      return bySets != 0 ? bySets : a.index.compareTo(b.index);
    });
  return {for (final m in order) m: work[m]!};
}

/// The muscles worth a reminder that got no work at all.
List<BodyMuscle> musclesMissed(Map<BodyMuscle, MuscleWork> work) => [
  for (final m in BodyMuscle.values)
    if (m.major && !work.containsKey(m)) m,
];
