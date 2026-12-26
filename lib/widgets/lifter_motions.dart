import 'lifter_motion.dart';
import 'motions/arms.dart';
import 'motions/back.dart';
import 'motions/chest.dart';
import 'motions/core.dart';
import 'motions/legs.dart';
import 'motions/shoulders.dart';

/// The exercises that have an animation, by id.
final Map<String, Motion> motions = {
  ...chestMotions,
  ...backMotions,
  ...shouldersMotions,
  ...armsMotions,
  ...legsMotions,
  ...coreMotions,
};
