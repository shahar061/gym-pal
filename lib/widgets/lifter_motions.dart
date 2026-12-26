import 'lifter_motion.dart';
import 'motions/arms.dart';
import 'motions/back.dart';
import 'motions/chest.dart';
import 'motions/core.dart';
import 'motions/legs.dart';
import 'motions/shoulders.dart';

/// The exercises that have an animation, by id.
final Map<String, Motion> motions = {
  ..._posed,
  for (final MapEntry(:key, :value) in _same.entries) key: _posed[value]!,
};

final _posed = {
  ...chestMotions,
  ...backMotions,
  ...shouldersMotions,
  ...armsMotions,
  ...legsMotions,
  ...coreMotions,
};

/// Exercises that look the same as another one, by that one's id.
const _same = {
  'Neck_Press': 'Barbell_Guillotine_Bench_Press',
  'Cross_Over_-_With_Bands': 'Cable_Crossover',
  'Smith_Machine_Decline_Press': 'Decline_Smith_Press',
  'Incline_Dumbbell_Bench_With_Palms_Facing_In':
      'Hammer_Grip_Incline_DB_Bench_Press',
  'Incline_Push-Up_Medium': 'Incline_Push-Up',
  'Push-Ups_With_Feet_Elevated': 'Decline_Push-Up',
};
