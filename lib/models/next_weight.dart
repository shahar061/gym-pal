import 'dart:math' as math;

import 'session.dart';

enum NextStep { more, same, less }

/// What to lift the next time an exercise comes up. The reps climb first, from
/// the fewest planned to the most, and then the weight goes up.
class NextWeight {
  const NextWeight._({
    required this.step,
    required this.from,
    required this.kg,
    required this.reps,
    required this.reachedAll,
  });

  final NextStep step;

  /// The sets this is based on, all with the same weight.
  final List<LoggedSet> from;
  final double kg;

  /// What to aim for on every set.
  final int reps;

  /// Every planned set had the most reps planned.
  final bool reachedAll;

  double get lastKg => from.first.kg;

  /// How much the weight changes.
  double get change => (kg - lastKg).abs();

  /// Looks at the last times [plan]'s exercise was done, newest first. Null
  /// when it was never done, or with different weights in one workout: there
  /// is no single weight to go on from then.
  static NextWeight? after(SessionExercise plan, List<List<LoggedSet>> times) {
    final last = times.firstOrNull;
    if (last == null || last.isEmpty || !_oneWeight(last)) return null;
    final kg = last.first.kg;
    final fewest = _fewest(last);
    final reachedAll = last.length >= plan.sets && fewest >= plan.maxReps;
    NextWeight next(NextStep step, double kg, int reps) => NextWeight._(
      step: step,
      from: last,
      kg: kg,
      reps: reps,
      reachedAll: reachedAll,
    );

    if (kg > 0 && reachedAll && kg + plan.weightStep <= LoggedSet.maxKg) {
      return next(NextStep.more, kg + plan.weightStep, plan.minReps);
    }
    final before = times.elementAtOrNull(1);
    final shortTwice =
        fewest < plan.minReps &&
        before != null &&
        before.isNotEmpty &&
        _oneWeight(before) &&
        before.first.kg == kg &&
        _fewest(before) < plan.minReps;
    if (shortTwice) {
      if (_lighter(plan, kg) case final less?) {
        return next(NextStep.less, less, plan.minReps);
      }
    }
    // Do the best set's reps on every set, and then one more.
    final most = last.map((s) => s.reps).reduce(math.max);
    final aim = most > fewest ? most : fewest + 1;
    return next(NextStep.same, kg, math.min(aim, plan.maxReps));
  }

  /// About 10% less, in steps that can be loaded. Null when it can't go lower.
  static double? _lighter(SessionExercise plan, double kg) {
    final step = plan.weightStep;
    final less = math.min((kg * 0.9 / step).floor() * step, kg - step);
    return less < (plan.usesBarbell ? barKg : step) ? null : less;
  }

  static bool _oneWeight(List<LoggedSet> sets) =>
      sets.every((s) => s.kg == sets.first.kg);

  static int _fewest(List<LoggedSet> sets) =>
      sets.map((s) => s.reps).reduce(math.min);
}
