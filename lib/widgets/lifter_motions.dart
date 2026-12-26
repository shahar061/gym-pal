import 'lifter_motion.dart';
import 'motions/arms.dart';
import 'motions/back.dart';
import 'motions/chest.dart';
import 'motions/core.dart';
import 'motions/legs.dart';
import 'motions/legs_jumps.dart';
import 'motions/legs_lifts.dart';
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
  ...legsLiftsMotions,
  ...legsJumpsMotions,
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
  'Kettlebell_Seesaw_Press': 'Alternating_Kettlebell_Press',
  'Seated_Dumbbell_Press': 'Dumbbell_Shoulder_Press',
  'Standing_Military_Press': 'Barbell_Shoulder_Press',
  'Leverage_Shoulder_Press': 'Machine_Shoulder_Military_Press',
  'Two-Arm_Kettlebell_Jerk': 'Double_Kettlebell_Jerk',
  'Front_Two-Dumbbell_Raise': 'Front_Dumbbell_Raise',
  'Dumbbell_Raise': 'Standing_Dumbbell_Upright_Row',
  'Lying_Rear_Delt_Raise': 'Dumbbell_Lying_Rear_Lateral_Raise',
  'Lying_One-Arm_Lateral_Raise': 'Dumbbell_Lying_One-Arm_Rear_Lateral_Raise',
  'Return_Push_from_Stance': 'Chest_Push_from_3_point_stance',
  'Standing_Two-Arm_Overhead_Throw': 'Catch_and_Overhead_Throw',
  'Standing_Dumbbell_Reverse_Curl': 'Dumbbell_Bicep_Curl',
  'Reverse_Cable_Curl': 'Standing_Biceps_Cable_Curl',
  'High_Cable_Curls': 'Overhead_Cable_Curl',
  'Flexor_Incline_Dumbbell_Curls': 'Incline_Dumbbell_Curl',
  'Machine_Bicep_Curl': 'Machine_Preacher_Curls',
  'Lying_Triceps_Press': 'EZ-Bar_Skullcrusher',
  'Reverse_Triceps_Bench_Press': 'Close-Grip_Barbell_Bench_Press',
  'Bench_Press_-_Powerlifting': 'Barbell_Bench_Press_-_Medium_Grip',
  'Parallel_Bar_Dip': 'Dips_-_Triceps_Version',
  'Cable_Rope_Overhead_Triceps_Extension':
      'Triceps_Overhead_Extension_with_Rope',
  'Cable_Wrist_Curl': 'Seated_Two-Arm_Palms-Up_Low-Pulley_Wrist_Curl',
  'Olympic_Squat': 'Barbell_Full_Squat',
  'Speed_Squats': 'Barbell_Squat',
  'Speed_Box_Squat': 'Box_Squat',
  'Front_Barbell_Squat': 'Front_Squat_Clean_Grip',
  'Lying_Machine_Squat': 'Hack_Squat',
  'Narrow_Stance_Hack_Squats': 'Hack_Squat',
  'Clean_Deadlift': 'Barbell_Deadlift',
  'One-Arm_Kettlebell_Clean': 'Kettlebell_Dead_Clean',
  'Double_Kettlebell_Alternating_Hang_Clean': 'Alternating_Hang_Clean',
  'Side_Hop-Sprint': 'Lateral_Cone_Hops',
  'Box_Jump_Multiple_Response': 'Front_Box_Jump',
  'Seated_Leg_Tucks': 'Seated_Flat_Bench_Leg_Pull-In',
  'Rope_Crunch': 'Cable_Crunch',
};
