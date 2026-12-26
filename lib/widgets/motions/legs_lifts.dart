import 'package:vector_math/vector_math_64.dart';

import '../lifter_body.dart';
import '../lifter_motion.dart';
import '../lifter_stage.dart';
import 'gear.dart';

final legsLiftsMotions = {
  'Barbell_Full_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.2, .33),
      lean: 28,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Narrow_Stance_Squats': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, 0.09),
      knee: Vector3(1, 0, .1),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.27, .47),
      lean: 38,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, 0.09),
      knee: Vector3(1, 0, .1),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Wide_Stance_Barbell_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .89),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, 0.36),
      knee: Vector3(.7, 0, 1),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.24, .46),
      lean: 32,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, 0.36),
      knee: Vector3(.7, 0, 1),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    mat: (-.5, .5),
    matWidth: 1.1,
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Squat_with_Bands': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.27, .47),
      lean: 38,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    matWidth: 1.2,
    gear: (stage, body) => stage
      ..ties(body.at(0, -.1, 0))
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Squat_with_Chains': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.27, .47),
      lean: 38,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    matWidth: 1.2,
    gear: (stage, body) => stage
      ..ties(body.at(0, -.1, 0), chains: true)
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Reverse_Band_Power_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.27, .47),
      lean: 38,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    matWidth: 1.3,
    gear: (stage, body) => stage
      ..ties(body.at(0, -.1, 0), up: true)
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Squats_-_With_Bands': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 2,
      hand: Vector3(.1, .1, .26),
      elbow: Vector3(1, .2, .5),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.25, .47),
      lean: 30,
      hand: Vector3(.1, .1, .26),
      elbow: Vector3(1, .2, .5),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    mat: (-.55, .5),
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage.band(Vector3(.03, .02, .17 * arm.root.z.sign), arm.tip);
      }
    },
  ),
  'Barbell_Squat_To_A_Bench': Motion(
    start: Pose(
      hip: Vector2(-.03, .92),
      lean: 6,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.37, .5),
      lean: 42,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    out: 'Sit back',
    back: 'Stand up',
    mat: (-.7, .5),
    matWidth: 1.1,
    gear: (stage, body) => stage
      ..crossBench(-.42, .42)
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Box_Squat': Motion(
    start: Pose(
      hip: Vector2(-.03, .92),
      lean: 6,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.37, .5),
      lean: 42,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    out: 'Sit back',
    back: 'Stand up',
    mat: (-.7, .5),
    matWidth: 1.1,
    gear: (stage, body) => stage
      ..block(-.42, .42, deep: .36)
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Box_Squat_with_Bands': Motion(
    start: Pose(
      hip: Vector2(-.03, .92),
      lean: 6,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.37, .5),
      lean: 42,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    out: 'Sit back',
    back: 'Stand up',
    mat: (-.7, .5),
    matWidth: 1.2,
    gear: (stage, body) => stage
      ..block(-.42, .42, deep: .36)
      ..ties(body.at(0, -.1, 0))
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Box_Squat_with_Chains': Motion(
    start: Pose(
      hip: Vector2(-.03, .92),
      lean: 6,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.37, .5),
      lean: 42,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    out: 'Sit back',
    back: 'Stand up',
    mat: (-.7, .5),
    matWidth: 1.2,
    gear: (stage, body) => stage
      ..block(-.42, .42, deep: .36)
      ..ties(body.at(0, -.1, 0), chains: true)
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Reverse_Band_Box_Squat': Motion(
    start: Pose(
      hip: Vector2(-.03, .92),
      lean: 6,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.37, .5),
      lean: 42,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    out: 'Sit back',
    back: 'Stand up',
    mat: (-.7, .5),
    matWidth: 1.2,
    gear: (stage, body) => stage
      ..block(-.42, .42, deep: .36)
      ..ties(body.at(0, -.1, 0), up: true)
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Front_Barbell_Squat_To_A_Bench': Motion(
    start: Pose(
      hip: Vector2(-.03, .91),
      lean: 2,
      hand: Vector3(-.01, .15, .24),
      elbow: Vector3(.2, 1, 0),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.34, .5),
      lean: 28,
      hand: Vector3(-.01, .15, .24),
      elbow: Vector3(.2, 1, 0),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Sit back',
    back: 'Stand up',
    mat: (-.7, .5),
    matWidth: 1.1,
    gear: (stage, body) => stage
      ..crossBench(-.4, .42)
      ..barbell(body.at(-.01, .13, 0)),
  ),
  'Dumbbell_Squat_To_A_Bench': Motion(
    start: Pose(
      hip: Vector2(-.03, .92),
      lean: 5,
      hand: Vector3(.04, .87, .3),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .18),
      knee: Vector3(1, 0, .35),
    ),
    end: Pose(
      hip: Vector2(-.37, .5),
      lean: 40,
      hand: Vector3(.0, .39, .32),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .18),
      knee: Vector3(1, 0, .35),
    ),
    out: 'Sit back',
    back: 'Stand up',
    mat: (-.7, .5),
    matWidth: 1.1,
    gear: (stage, body) => stage
      ..crossBench(-.42, .42)
      ..dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Front_Squats_With_Two_Kettlebells': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 2,
      hand: Vector3(.12, .16, .15),
      elbow: Vector3(1, .3, .3),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.22, .46),
      lean: 20,
      hand: Vector3(.12, .16, .15),
      elbow: Vector3(1, .3, .3),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    gear: (stage, body) => stage.kettlebells(body, way: Vector3(-.3, -.5, .8)),
  ),
  'Frankenstein_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 2,
      hand: Vector3(-.02, .53, .17),
      elbow: Vector3(1, 0, .3),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.23, .47),
      lean: 18,
      hand: Vector3(-.02, .53, .17),
      elbow: Vector3(1, 0, .3),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -40,
    mat: (-.55, .65),
    gear: (stage, body) => stage.barbell(body.at(-.01, .13, 0)),
  ),
  'Jerk_Dip_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 2,
      hand: Vector3(-.01, .15, .24),
      elbow: Vector3(.2, 1, 0),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.08, .78),
      lean: 3,
      hand: Vector3(-.01, .15, .24),
      elbow: Vector3(.2, 1, 0),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Dip',
    back: 'Drive up',
    gear: (stage, body) => stage.barbell(body.at(-.01, .13, 0)),
  ),
  'Zercher_Squats': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 2,
      hand: Vector3(.14, .3, .1),
      elbow: Vector3(1, -.1, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.24, .46),
      lean: 26,
      hand: Vector3(.14, .3, .1),
      elbow: Vector3(1, -.1, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    gear: (stage, body) => stage.barbell(
      (body.arms.first.joint + body.arms.last.joint) * .5 +
          Vector3(.05, .02, 0),
    ),
  ),
  'Barbell_Hack_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.13, .89, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
    ),
    end: Pose(
      hip: Vector2(-.02, .54),
      lean: 16,
      hand: Vector3(-.2, .52, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .12, .17),
      knee: Vector3(1, 0, .35),
      toes: -15,
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: 140,
    mat: (-.55, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Overhead_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .93),
      lean: 0,
      hand: Vector3(-.02, 1.87, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .4),
    ),
    end: Pose(
      hip: Vector2(-.23, .43),
      lean: 24,
      hand: Vector3(-.01, 1.32, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .4),
    ),
    out: 'Lower',
    back: 'Stand up',
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'One-Arm_Overhead_Kettlebell_Squats': Motion(
    start: Pose(
      hip: Vector2(0, .93),
      lean: 0,
      hand: Vector3(0, 1.92, .22),
      elbow: Vector3(.3, -.5, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .4),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    end: Pose(
      hip: Vector2(-.23, .45),
      lean: 20,
      hand: Vector3(-.02, 1.4, .22),
      elbow: Vector3(.3, -.5, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .4),
      left: Side(hand: Vector3(.12, .78, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Lower',
    back: 'Stand up',
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(-.5, -.5, .6)),
  ),
  'Snatch_Balance': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.1, 1.48, .42),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .4),
    ),
    steps: [
      Pose(
        hip: Vector2(-.08, .8),
        lean: 5,
        hand: Vector3(-.1, 1.36, .42),
        elbow: Vector3(0, -1, .4),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .4),
      ),
      Pose(
        hip: Vector2(-.1, .76),
        lean: 8,
        hand: Vector3(-.05, 1.6, .42),
        elbow: Vector3(-.1, -.7, .8),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .4),
      ),
    ],
    end: Pose(
      hip: Vector2(-.23, .43),
      lean: 24,
      hand: Vector3(-.01, 1.32, .42),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .4),
    ),
    out: 'Drop under the bar',
    back: 'Stand up',
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Heaving_Snatch_Balance': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.1, 1.48, .42),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .4),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 3,
        hand: Vector3(-.1, 1.38, .42),
        elbow: Vector3(0, -1, .4),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .4),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(-.08, 1.62, .42),
        elbow: Vector3(0, -1, .4),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .4),
      ),
      Pose(
        hip: Vector2(-.12, .72),
        lean: 12,
        hand: Vector3(-.04, 1.55, .42),
        elbow: Vector3(-.2, -.6, .9),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .4),
      ),
    ],
    end: Pose(
      hip: Vector2(-.23, .43),
      lean: 24,
      hand: Vector3(-.01, 1.32, .42),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .4),
    ),
    out: 'Dip, drive and drop under',
    back: 'Stand up',
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Jefferson_Squats': Motion(
    start: Pose(
      hip: Vector2(0, .9),
      lean: 4,
      hand: Vector3(.22, .84, .02),
      elbow: Vector3(-.2, 0, 1),
      ankle: Vector3(0, .09, .3),
      knee: Vector3(.7, 0, 1),
      left: Side(hand: Vector3(-.16, .84, -.02), elbow: Vector3(-.6, 0, -1)),
    ),
    end: Pose(
      hip: Vector2(-.18, .5),
      lean: 24,
      hand: Vector3(.22, .4, .02),
      elbow: Vector3(-.2, 0, 1),
      ankle: Vector3(0, .09, .3),
      knee: Vector3(.7, 0, 1),
      left: Side(hand: Vector3(-.14, .4, -.02), elbow: Vector3(-.6, 0, -1)),
    ),
    out: 'Lower',
    back: 'Stand up',
    mat: (-.9, .9),
    matWidth: 0.9,
    gear: (stage, body) {
      final hand = Vector3(
        .02,
        (body.arms.first.tip.y + body.arms.last.tip.y) / 2,
        0,
      );
      stage.rod(hand - Vector3(.8, 0, 0), hand + Vector3(.8, 0, 0));
      for (final side in [1.0, -1.0]) {
        stage
          ..disc(
            hand + Vector3(.6 * side, 0, 0),
            .2,
            .04,
            axis: Vector3(1, 0, 0),
          )
          ..disc(
            hand + Vector3(.65 * side, 0, 0),
            .15,
            .04,
            axis: Vector3(1, 0, 0),
          );
      }
    },
  ),
  'One_Leg_Barbell_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .86),
      lean: 8,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.16, .09, .1),
      knee: Vector3(1, 0, .1),
      handsHeld: true,
      left: Side(
        ankle: Vector3(-.62, .53, -.1),
        knee: Vector3(1, -.6, -.1),
        toes: -85,
      ),
    ),
    end: Pose(
      hip: Vector2(-.08, .55),
      lean: 22,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.16, .09, .1),
      knee: Vector3(1, 0, .1),
      handsHeld: true,
      left: Side(
        ankle: Vector3(-.62, .53, -.1),
        knee: Vector3(1, -.6, -.1),
        toes: -85,
      ),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -30,
    mat: (-.95, .6),
    matWidth: 1.1,
    gear: (stage, body) => stage
      ..crossBench(-.72, .42)
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Smith_Single-Leg_Split_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .86),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.16, .09, .1),
      knee: Vector3(1, 0, .1),
      handsHeld: true,
      left: Side(
        ankle: Vector3(-.62, .53, -.1),
        knee: Vector3(1, -.6, -.1),
        toes: -85,
      ),
    ),
    end: Pose(
      hip: Vector2(.02, .55),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.16, .09, .1),
      knee: Vector3(1, 0, .1),
      handsHeld: true,
      left: Side(
        ankle: Vector3(-.62, .53, -.1),
        knee: Vector3(1, -.6, -.1),
        toes: -85,
      ),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -30,
    mat: (-.95, .6),
    matWidth: 1.2,
    gear: (stage, body) {
      final bar = body.at(0, -.1, 0);
      stage
        ..smithRails(bar.x)
        ..crossBench(-.72, .42)
        ..barbell(bar);
    },
  ),
  'Suspended_Split_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .86),
      lean: 8,
      hand: Vector3(.3, 1.12, .1),
      elbow: Vector3(-.4, -.6, 1),
      ankle: Vector3(.16, .09, .1),
      knee: Vector3(1, 0, .1),
      left: Side(
        ankle: Vector3(-.62, .53, -.1),
        knee: Vector3(1, -.6, -.1),
        toes: -85,
      ),
    ),
    end: Pose(
      hip: Vector2(-.08, .55),
      lean: 20,
      hand: Vector3(.34, .84, .1),
      elbow: Vector3(-.4, -.6, 1),
      ankle: Vector3(.16, .09, .1),
      knee: Vector3(1, 0, .1),
      left: Side(
        ankle: Vector3(-.62, .53, -.1),
        knee: Vector3(1, -.6, -.1),
        toes: -85,
      ),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -30,
    mat: (-.95, .6),
    matWidth: 1.1,
    gear: (stage, body) => stage
      ..rod(
        Vector3(-.62, 2.1, 0),
        Vector3(-.62, .5, -.1),
        radius: .009,
        tone: Tone.pad,
      )
      ..rod(
        Vector3(-.62, 2.1, -.4),
        Vector3(-.62, 2.1, .4),
        radius: .025,
        tone: Tone.frame,
      ),
  ),
  'Kneeling_Squat': Motion(
    start: Pose(
      hip: Vector2(-.1, .53),
      lean: 4,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(-.52, .1, .12),
      knee: Vector3(1, -.6, .2),
      toes: 180,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.4, .37),
      lean: 28,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(-.52, .1, .12),
      knee: Vector3(1, -.6, .2),
      toes: 180,
      handsHeld: true,
    ),
    out: 'Sit back',
    back: 'Kneel up',
    mat: (-.85, .4),
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Kneeling_Jump_Squat': Motion(
    start: Pose(
      hip: Vector2(-.4, .345),
      lean: 28,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(-.52, .1, .12),
      knee: Vector3(1, -.6, .2),
      toes: 180,
      handsHeld: true,
    ),
    steps: [
      Pose(
        hip: Vector2(-.12, .7),
        lean: 14,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(-.42, .22, .14),
        knee: Vector3(1, -.6, .2),
        toes: 120,
        handsHeld: true,
      ),
      Pose(
        hip: Vector2(-.1, .74),
        lean: 16,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(-.12, .3, .16),
        knee: Vector3(1, 0, .3),
        toes: 20,
        handsHeld: true,
      ),
    ],
    end: Pose(
      hip: Vector2(-.22, .48),
      lean: 30,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      toes: 0,
      handsHeld: true,
    ),
    out: 'Jump onto the feet',
    back: 'Kneel back down',
    liftsFirst: true,
    mat: (-.9, .55),
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Weighted_Jump_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    steps: [
      Pose(
        hip: Vector2(-.2, .6),
        lean: 30,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(0, .09, .17),
        knee: Vector3(1, 0, .35),
        handsHeld: true,
      ),
      Pose(
        hip: Vector2(0, .96),
        lean: 4,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(0, .11, .17),
        knee: Vector3(1, 0, .35),
        toes: -15,
        handsHeld: true,
      ),
    ],
    end: Pose(
      hip: Vector2(0, 1.16),
      lean: 2,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .3, .17),
      knee: Vector3(1, 0, .35),
      toes: -50,
      handsHeld: true,
    ),
    out: 'Dip and jump',
    back: 'Land softly',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Weighted_Sissy_Squat': Motion(
    start: Pose(
      hip: Vector2(.02, .98),
      lean: -4,
      hand: Vector3(.46, 1.2, .28),
      elbow: Vector3(0, -1, .3),
      ankle: Vector3(0, .15, .11),
      knee: Vector3(1, 0, .1),
      toes: -35,
      left: Side(hand: Vector3(.17, 1.32, -.03), elbow: Vector3(0, -.6, -1)),
    ),
    end: Pose(
      hip: Vector2(.2, .62),
      lean: -38,
      hand: Vector3(.46, 1.05, .28),
      elbow: Vector3(0, -1, .3),
      ankle: Vector3(0, .15, .11),
      knee: Vector3(1, 0, .1),
      toes: -35,
      left: Side(hand: Vector3(.02, 1.02, -.03), elbow: Vector3(0, -.6, -1)),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -30,
    mat: (-.6, .75),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..box(
          Vector3(.5, .85, .3),
          Vector3(.08, 1.7, .08),
          Tone.frame,
          behind: false,
        )
        ..disc(body.at(.12, .15, 0), .13, .035, axis: body.chestFront);
    },
  ),
  'Squat_with_Plate_Movers': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    steps: [
      Pose(
        hip: Vector2(0, .9),
        lean: 3,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(0, .09, .42),
        knee: Vector3(.9, 0, .6),
        aside: 0.1,
        handsHeld: true,
      ),
    ],
    end: Pose(
      hip: Vector2(-.22, .5),
      lean: 34,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .42),
      knee: Vector3(.8, 0, .8),
      aside: 0.12,
      handsHeld: true,
    ),
    out: 'Slide the plate and squat',
    back: 'Stand up',
    mat: (-.55, .5),
    matWidth: 1.6,
    gear: (stage, body) => stage
      ..disc(
        Vector3(.03, .05, body.legs.first.tip.z + .2),
        .16,
        .04,
        axis: Vector3(0, 1, 0),
      )
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Chair_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .9),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.28, .09, .15),
      knee: Vector3(1, .1, .2),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(0, .5),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.28, .09, .15),
      knee: Vector3(1, .1, .2),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    mat: (-.5, .65),
    matWidth: 1.2,
    gear: (stage, body) {
      final bar = body.at(0, -.1, 0);
      stage
        ..smithRails(bar.x)
        ..barbell(bar);
    },
  ),
  'Narrow_Stance_Leg_Press': Motion(
    start: Pose(
      hip: Vector2(0, .4),
      lean: -50,
      hand: Vector3(0, .36, .27),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.58, .98, .07),
      knee: Vector3(-.7, .7, .08),
      toes: 135,
    ),
    end: Pose(
      hip: Vector2(0, .4),
      lean: -50,
      hand: Vector3(0, .36, .27),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.37, .77, .07),
      knee: Vector3(-.7, .7, .08),
      toes: 135,
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 30,
    mat: (-.5, 1.15),
    gear: (stage, body) => stage.legPress(body),
  ),
  'Smith_Machine_Leg_Press': Motion(
    start: Pose(
      hip: Vector2(.1, .13),
      lean: -90,
      hand: Vector3(-.3, .06, .5),
      elbow: Vector3(0, .1, 1),
      ankle: Vector3(.12, .92, .13),
      knee: Vector3(-1, .3, .2),
      toes: 95,
    ),
    end: Pose(
      hip: Vector2(.1, .13),
      lean: -90,
      hand: Vector3(-.3, .06, .5),
      elbow: Vector3(0, .1, 1),
      ankle: Vector3(.12, .6, .13),
      knee: Vector3(-1, .3, .2),
      toes: 95,
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 40,
    mat: (-.75, .6),
    matWidth: 1.2,
    gear: (stage, body) {
      final foot = Vector3(.1, body.legs.first.tip.y + .1, 0);
      stage
        ..smithRails(.1)
        ..barbell(foot);
    },
  ),
  'Weighted_Squat': Motion(
    start: Pose(
      hip: Vector2(0, 1.32),
      lean: 4,
      hand: Vector3(.22, 1.2, .1),
      elbow: Vector3(-.6, 0, 1),
      ankle: Vector3(0, .52, .3),
      knee: Vector3(.7, 0, 1),
    ),
    end: Pose(
      hip: Vector2(-.18, .92),
      lean: 22,
      hand: Vector3(.22, .86, .1),
      elbow: Vector3(-.6, 0, 1),
      ankle: Vector3(0, .52, .3),
      knee: Vector3(.7, 0, 1),
    ),
    out: 'Lower',
    back: 'Stand up',
    mat: (-.6, .6),
    matWidth: 1,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage
          ..box(
            Vector3(0, .19, .32 * side),
            Vector3(.7, .36, .22),
            Tone.frame,
            behind: false,
          )
          ..box(
            Vector3(0, .4, .32 * side),
            Vector3(.8, .06, .26),
            Tone.pad,
            behind: false,
          );
      }
      final hip = body.hip;
      stage
        ..rod(
          hip + Vector3(.1, -.05, 0),
          Vector3(hip.x + .06, hip.y - .3, 0),
          radius: .008,
        )
        ..disc(Vector3(hip.x + .06, hip.y - .42, 0), .13, .06);
    },
  ),
  'Kettlebell_Pistol_Squat': Motion(
    start: Pose(
      hip: Vector2(-.02, .92),
      lean: 4,
      hand: Vector3(.25, 1.12, .06),
      elbow: Vector3(-.5, -1, .5),
      ankle: Vector3(0, .09, .06),
      knee: Vector3(1, 0, .1),
      aside: 0.04,
      left: Side(
        ankle: Vector3(.3, .16, -.12),
        knee: Vector3(1, .3, 0),
        toes: 10,
      ),
    ),
    end: Pose(
      hip: Vector2(-.22, .38),
      lean: 36,
      hand: Vector3(.34, .72, .06),
      elbow: Vector3(-.5, -1, .5),
      ankle: Vector3(0, .09, .06),
      knee: Vector3(1, 0, .1),
      aside: 0.04,
      left: Side(
        ankle: Vector3(.6, .3, -.12),
        knee: Vector3(1, .3, 0),
        toes: 60,
      ),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -35,
    mat: (-.6, .8),
    gear: (stage, body) => stage.kettlebell(body.hands),
  ),
  'Smith_Machine_Pistol_Squat': Motion(
    start: Pose(
      hip: Vector2(-.02, .92),
      lean: 4,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .06),
      knee: Vector3(1, 0, .1),
      aside: 0.04,
      handsHeld: true,
      left: Side(
        ankle: Vector3(.3, .16, -.12),
        knee: Vector3(1, .3, 0),
        toes: 10,
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(-.12, .68),
        lean: 16,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(0, .09, .06),
        knee: Vector3(1, 0, .1),
        aside: 0.04,
        handsHeld: true,
        left: Side(
          ankle: Vector3(.46, .22, -.12),
          knee: Vector3(1, .3, 0),
          toes: 35,
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(-.18, .4),
      lean: 26,
      hand: Vector3(.44, .84, .1),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .06),
      knee: Vector3(1, 0, .1),
      aside: 0.04,
      handsHeld: true,
      left: Side(
        ankle: Vector3(.6, .3, -.12),
        knee: Vector3(1, .3, 0),
        toes: 60,
      ),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -35,
    mat: (-.6, .8),
    matWidth: 1.2,
    gear: (stage, body) {
      final bar = body.at(0, -.1, 0);
      stage
        ..smithRails(bar.x)
        ..barbell(bar);
    },
  ),
  'Single-Leg_High_Box_Squat': Motion(
    start: Pose(
      hip: Vector2(-.02, .92),
      lean: 4,
      hand: Vector3(.4, 1.16, .1),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(0, .09, .06),
      knee: Vector3(1, 0, .1),
      aside: 0.04,
      left: Side(
        ankle: Vector3(.3, .16, -.12),
        knee: Vector3(1, .3, 0),
        toes: 10,
      ),
    ),
    end: Pose(
      hip: Vector2(-.34, .59),
      lean: 36,
      hand: Vector3(.3, .98, .1),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(0, .09, .06),
      knee: Vector3(1, 0, .1),
      aside: 0.04,
      left: Side(
        ankle: Vector3(.48, .26, -.12),
        knee: Vector3(1, .3, 0),
        toes: 40,
      ),
    ),
    out: 'Sit back',
    back: 'Stand up',
    yaw: -35,
    mat: (-.6, .8),
    gear: (stage, body) => stage.block(-.4, .5, deep: .36),
  ),
  'Snatch_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.32, .46),
      lean: 66,
      hand: Vector3(.09, .2, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.1, .96, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.16, .56, .46),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Sumo_Deadlift_with_Bands': Motion(
    start: Pose(
      hip: Vector2(-.25, .47),
      lean: 58,
      hand: Vector3(.08, .2, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(.6, 0, 1),
    ),
    end: Pose(
      hip: Vector2(0, .89),
      lean: 0,
      hand: Vector3(.11, .86, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(.6, 0, 1),
    ),
    handVia: Vector3(.16, .53, .14),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.5, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..ties(body.rightHand)
        ..barbell(body.rightHand);
    },
  ),
  'Sumo_Deadlift_with_Chains': Motion(
    start: Pose(
      hip: Vector2(-.25, .47),
      lean: 58,
      hand: Vector3(.08, .2, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(.6, 0, 1),
    ),
    end: Pose(
      hip: Vector2(0, .89),
      lean: 0,
      hand: Vector3(.11, .86, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(.6, 0, 1),
    ),
    handVia: Vector3(.16, .53, .14),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.5, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..ties(body.rightHand, chains: true)
        ..barbell(body.rightHand);
    },
  ),
  'Reverse_Band_Sumo_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.25, .47),
      lean: 58,
      hand: Vector3(.08, .2, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(.6, 0, 1),
    ),
    end: Pose(
      hip: Vector2(0, .89),
      lean: 0,
      hand: Vector3(.11, .86, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(.6, 0, 1),
    ),
    handVia: Vector3(.16, .53, .14),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.5, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..ties(body.rightHand, up: true)
        ..barbell(body.rightHand);
    },
  ),
  'Cable_Deadlifts': Motion(
    start: Pose(
      hip: Vector2(-.26, .52),
      lean: 45,
      hand: Vector3(.04, .4, .3),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, .89, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -45,
    mat: (-.5, .5),
    matWidth: 2.3,
    gear: (stage, body) => stage.towers(body, .15),
  ),
  'Rickshaw_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.24, .56),
      lean: 46,
      hand: Vector3(.0, .4, .31),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.0, .89, .31),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.95, .95),
    matWidth: 1.1,
    gear: (stage, body) {
      final y0 = body.rightHand.y;
      for (final side in [1.0, -1.0]) {
        final z = .36 * side;
        final y = body.rightHand.y;
        stage
          ..rod(
            Vector3(-.75, y - .12, z),
            Vector3(.75, y - .12, z),
            radius: .025,
            tone: Tone.frame,
          )
          ..rod(Vector3(0, y, .29 * side), Vector3(0, y, z), radius: .016)
          ..rod(Vector3(-.1, y - .12, z), Vector3(-.1, y, z), radius: .014)
          ..rod(Vector3(.1, y - .12, z), Vector3(.1, y, z), radius: .014)
          ..rod(Vector3(-.1, y, z), Vector3(.1, y, z), radius: .016);
        for (final x in [-.6, .6]) {
          stage.disc(Vector3(x, y - .12, .43 * side), .2, .06);
        }
      }
      for (final x in [-.75, .75]) {
        stage.rod(
          Vector3(x, y0 - .12, -.36),
          Vector3(x, y0 - .12, .36),
          radius: .025,
          tone: Tone.frame,
        );
      }
    },
  ),
  'Leverage_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.24, .56),
      lean: 46,
      hand: Vector3(.0, .4, .31),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.0, .89, .31),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-1.15, .7),
    matWidth: 1.1,
    gear: (stage, body) {
      stage.tower(-.95, 1);
      for (final arm in body.arms) {
        final z = arm.tip.z + .09 * arm.tip.z.sign;
        final y = arm.tip.y;
        stage
          ..rod(
            Vector3(-.95, .6, z),
            Vector3(.45, y, z),
            radius: .025,
            tone: Tone.frame,
          )
          ..rod(arm.tip, Vector3(arm.tip.x, y, z), radius: .016)
          ..disc(Vector3(.36, y, z + .07 * z.sign), .2, .05);
      }
      stage.rod(
        Vector3(-.95, .6, -.42),
        Vector3(-.95, .6, .42),
        radius: .025,
        tone: Tone.frame,
      );
    },
  ),
  'Car_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.24, .56),
      lean: 46,
      hand: Vector3(.0, .4, .31),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.0, .89, .31),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.6, 2.05),
    matWidth: 1.3,
    gear: (stage, body) {
      final y = body.rightHand.y;
      final tilt = (y - .4) * .9;
      for (final side in [1.0, -1.0]) {
        final z = .4 * side;
        stage
          ..rod(
            Vector3(-.3, y - .02, z),
            Vector3(.95, .42 + tilt * .5, z),
            radius: .025,
            tone: Tone.frame,
          )
          ..rod(Vector3(0, y, .29 * side), Vector3(0, y, z), radius: .016)
          ..disc(Vector3(1.75, .2, .5 * side), .2, .12);
      }
      stage
        ..box(
          Vector3(1.4, .45 + tilt * .3, 0),
          Vector3(1, .3, .8),
          Tone.steel,
          behind: false,
        )
        ..box(
          Vector3(1.5, .72 + tilt * .3, 0),
          Vector3(.6, .26, .7),
          Tone.frame,
          behind: false,
        );
    },
  ),
  'One-Arm_Side_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.24, .56),
      lean: 46,
      hand: Vector3(.02, .3, .34),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.12, .62, -.22), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.02, .88, .3),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0, .9, -.27), elbow: Vector3(-1, 0, -.6)),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -60,
    mat: (-.9, .9),
    matWidth: 1,
    gear: (stage, body) {
      final hand = body.rightHand;
      stage.rod(hand - Vector3(.8, 0, 0), hand + Vector3(.8, 0, 0));
      for (final side in [1.0, -1.0]) {
        stage
          ..disc(
            hand + Vector3(.6 * side, 0, 0),
            .2,
            .04,
            axis: Vector3(1, 0, 0),
          )
          ..disc(
            hand + Vector3(.65 * side, 0, 0),
            .15,
            .04,
            axis: Vector3(1, 0, 0),
          );
      }
    },
  ),
  'Romanian_Deadlift_from_Deficit': Motion(
    start: Pose(
      hip: Vector2(0, 1.04),
      lean: 3,
      hand: Vector3(.13, 1.01, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .19, .12),
    ),
    end: Pose(
      hip: Vector2(-.24, .93),
      lean: 80,
      hand: Vector3(.18, .5, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .19, .12),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: 50,
    mat: (-.45, .5),
    gear: (stage, body) {
      stage
        ..block(.04, .1, width: .6)
        ..barbell(body.rightHand);
    },
  ),
  'Wide_Stance_Stiff_Legs': Motion(
    start: Pose(
      hip: Vector2(0, .89),
      lean: 3,
      hand: Vector3(.13, .86, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(1, 0, .3),
    ),
    end: Pose(
      hip: Vector2(-.18, .86),
      lean: 88,
      hand: Vector3(.24, .36, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(1, 0, .3),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: 50,
    mat: (-.45, .6),
    matWidth: 1.1,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Smith_Machine_Stiff-Legged_Deadlift': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(.13, .91, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      knee: Vector3(1, 0, .1),
    ),
    end: Pose(
      hip: Vector2(-.22, .9),
      lean: 80,
      hand: Vector3(.13, .47, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      knee: Vector3(1, 0, .1),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: 50,
    mat: (-.5, .55),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(.13)
        ..barbell(body.rightHand);
    },
  ),
  'Kettlebell_One-Legged_Deadlift': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(.08, .88, .2),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      aside: 0.04,
      left: Side(
        hand: Vector3(0, .9, -.28),
        elbow: Vector3(-1, 0, -.3),
        ankle: Vector3(-.1, .1, -.1),
        knee: Vector3(1, 0, -.1),
        toes: 0,
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(-.05, .93),
        lean: 38,
        hand: Vector3(.24, .7, .17),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        aside: 0.04,
        left: Side(
          hand: Vector3(.16, .72, -.3),
          elbow: Vector3(-1, 0, -.3),
          ankle: Vector3(-.58, .45, -.09),
          knee: Vector3(.4, -1, -.05),
          toes: -60,
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(-.06, .92),
      lean: 78,
      hand: Vector3(.36, .52, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      aside: 0.04,
      left: Side(
        hand: Vector3(.3, .55, -.32),
        elbow: Vector3(-1, 0, -.3),
        ankle: Vector3(-.88, 1.0, -.08),
        knee: Vector3(0, -1, 0),
        toes: -90,
      ),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: 45,
    mat: (-.95, .7),
    gear: (stage, body) => stage.kettlebells(body, left: false),
  ),
  'Band_Good_Morning': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.24, .87),
      lean: 75,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: 50,
    mat: (-.45, .6),
    gear: (stage, body) {
      final neck = body.at(-.02, -.06, 0);
      for (final side in [1.0, -1.0]) {
        stage.band(
          Vector3(.03, .02, .1 * side),
          neck + Vector3(0, 0, .1 * side),
        );
      }
      stage.band(neck - Vector3(0, 0, .1), neck + Vector3(0, 0, .1));
    },
  ),
  'Good_Morning_off_Pins': Motion(
    start: Pose(
      hip: Vector2(-.24, .87),
      lean: 75,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, .6),
    matWidth: 1.2,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.2, .47, .5 * side),
          Vector3(.4, .94, .07),
          Tone.frame,
          behind: stage.depthOf(Vector3(0, 0, side)) < 0,
        );
      }
      stage.barbell(body.at(0, -.1, 0));
    },
  ),
  'Hanging_Bar_Good_Morning': Motion(
    start: Pose(
      hip: Vector2(-.24, .87),
      lean: 75,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, .6),
    matWidth: 1.2,
    gear: (stage, body) {
      final bar = body.at(0, -.1, 0);
      for (final side in [1.0, -1.0]) {
        stage.rod(
          Vector3(.2, 2.15, .5 * side),
          Vector3(bar.x, bar.y, .5 * side),
          radius: .01,
          tone: Tone.pad,
        );
      }
      stage
        ..rod(
          Vector3(.2, 2.15, -.7),
          Vector3(.2, 2.15, .7),
          radius: .025,
          tone: Tone.frame,
        )
        ..barbell(bar);
    },
  ),
  'Band_Good_Morning_Pull_Through': Motion(
    start: Pose(
      hip: Vector2(-.24, .87),
      lean: 75,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    out: 'Stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-1.2, .6),
    gear: (stage, body) {
      final neck = body.at(-.02, -.06, 0);
      stage.box(
        Vector3(-1.05, .5, 0),
        Vector3(.1, 1, .1),
        Tone.frame,
        behind: stage.depthOf(Vector3(-1, 0, 0)) < 0,
      );
      for (final side in [1.0, -1.0]) {
        stage.band(Vector3(-1, .3, 0), neck + Vector3(0, 0, .09 * side));
      }
    },
  ),
  'Power_Clean': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 36,
        hand: Vector3(.1, .6, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.16, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.05, .88),
        lean: 4,
        hand: Vector3(.24, 1.26, .27),
        elbow: Vector3(.1, -.4, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.1, .8),
        lean: 6,
        hand: Vector3(.16, 1.25, .25),
        elbow: Vector3(1, -.5, .5),
        ankle: Vector3(0, .09, .17),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.17, 1.4, .25),
      elbow: Vector3(1, -.5, .5),
      ankle: Vector3(0, .09, .15),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Clean': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 36,
        hand: Vector3(.1, .6, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.16, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.05, .88),
        lean: 4,
        hand: Vector3(.24, 1.26, .27),
        elbow: Vector3(.1, -.4, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.2, .47),
        lean: 14,
        hand: Vector3(.12, .97, .25),
        elbow: Vector3(1, -.4, .5),
        ankle: Vector3(0, .09, .18),
        knee: Vector3(1, 0, .35),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.17, 1.4, .25),
      elbow: Vector3(1, -.5, .5),
      ankle: Vector3(0, .09, .15),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Clean_from_Blocks': Motion(
    start: Pose(
      hip: Vector2(-.3, .62),
      lean: 54,
      hand: Vector3(.1, .37, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 36,
        hand: Vector3(.1, .6, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.16, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.05, .88),
        lean: 4,
        hand: Vector3(.24, 1.26, .27),
        elbow: Vector3(.1, -.4, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.2, .47),
        lean: 14,
        hand: Vector3(.12, .97, .25),
        elbow: Vector3(1, -.4, .5),
        ankle: Vector3(0, .09, .18),
        knee: Vector3(1, 0, .35),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.17, 1.4, .25),
      elbow: Vector3(1, -.5, .5),
      ankle: Vector3(0, .09, .15),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    matWidth: 1.7,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.1, .08, .64 * side),
          Vector3(.4, .16, .24),
          Tone.frame,
          behind: false,
        );
      }
      stage.barbell(body.rightHand);
    },
  ),
  'Power_Clean_from_Blocks': Motion(
    start: Pose(
      hip: Vector2(-.3, .62),
      lean: 54,
      hand: Vector3(.1, .37, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 36,
        hand: Vector3(.1, .6, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.16, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.05, .88),
        lean: 4,
        hand: Vector3(.24, 1.26, .27),
        elbow: Vector3(.1, -.4, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.1, .8),
        lean: 6,
        hand: Vector3(.16, 1.25, .25),
        elbow: Vector3(1, -.5, .5),
        ankle: Vector3(0, .09, .17),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.17, 1.4, .25),
      elbow: Vector3(1, -.5, .5),
      ankle: Vector3(0, .09, .15),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    matWidth: 1.7,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.1, .08, .64 * side),
          Vector3(.4, .16, .24),
          Tone.frame,
          behind: false,
        );
      }
      stage.barbell(body.rightHand);
    },
  ),
  'Hang_Clean': Motion(
    start: Pose(
      hip: Vector2(-.1, .89),
      lean: 24,
      hand: Vector3(.17, .81, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.16, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.05, .88),
        lean: 4,
        hand: Vector3(.24, 1.26, .27),
        elbow: Vector3(.1, -.4, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.2, .47),
        lean: 14,
        hand: Vector3(.12, .97, .25),
        elbow: Vector3(1, -.4, .5),
        ankle: Vector3(0, .09, .18),
        knee: Vector3(1, 0, .35),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.17, 1.4, .25),
      elbow: Vector3(1, -.5, .5),
      ankle: Vector3(0, .09, .15),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Hang_Clean_-_Below_the_Knees': Motion(
    start: Pose(
      hip: Vector2(-.24, .74),
      lean: 52,
      hand: Vector3(.1, .48, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 36,
        hand: Vector3(.1, .6, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.16, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.05, .88),
        lean: 4,
        hand: Vector3(.24, 1.26, .27),
        elbow: Vector3(.1, -.4, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.2, .47),
        lean: 14,
        hand: Vector3(.12, .97, .25),
        elbow: Vector3(1, -.4, .5),
        ankle: Vector3(0, .09, .18),
        knee: Vector3(1, 0, .35),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.17, 1.4, .25),
      elbow: Vector3(1, -.5, .5),
      ankle: Vector3(0, .09, .15),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Smith_Machine_Hang_Power_Clean': Motion(
    start: Pose(
      hip: Vector2(-.1, .89),
      lean: 24,
      hand: Vector3(.15, .81, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.15, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.05, .88),
        lean: 4,
        hand: Vector3(.15, 1.24, .3),
        elbow: Vector3(.1, -.2, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.1, .8),
        lean: 6,
        hand: Vector3(.15, 1.25, .25),
        elbow: Vector3(1, -.5, .5),
        ankle: Vector3(0, .09, .17),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.15, 1.4, .25),
      elbow: Vector3(1, -.5, .5),
      ankle: Vector3(0, .09, .15),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(.15)
        ..barbell(body.rightHand);
    },
  ),
  'Clean_Pull': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 36,
        hand: Vector3(.1, .6, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.02, .93),
        lean: 8,
        hand: Vector3(.14, .85, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .98),
      lean: -3,
      hand: Vector3(.16, 1.08, .26),
      elbow: Vector3(-.3, .4, 1),
      ankle: Vector3(0, .15, .12),
      toes: -25,
    ),
    out: 'Pull up fast',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Power_Snatch': Motion(
    start: Pose(
      hip: Vector2(-.32, .46),
      lean: 66,
      hand: Vector3(.09, .2, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .76),
        lean: 40,
        hand: Vector3(.12, .62, .46),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.15, 1.16, .46),
        elbow: Vector3(-.2, .4, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.04, .9),
        lean: 3,
        hand: Vector3(.26, 1.52, .44),
        elbow: Vector3(-.1, 0, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.1, .78),
        lean: 8,
        hand: Vector3(0, 1.72, .42),
        elbow: Vector3(-.2, -.3, 1),
        ankle: Vector3(0, .09, .18),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.02, 1.87, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .18),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Snatch': Motion(
    start: Pose(
      hip: Vector2(-.32, .46),
      lean: 66,
      hand: Vector3(.09, .2, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .76),
        lean: 40,
        hand: Vector3(.12, .62, .46),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.15, 1.16, .46),
        elbow: Vector3(-.2, .4, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.04, .9),
        lean: 3,
        hand: Vector3(.26, 1.52, .44),
        elbow: Vector3(-.1, 0, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.22, .45),
        lean: 24,
        hand: Vector3(0, 1.34, .42),
        elbow: Vector3(-.2, -.3, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .4),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.02, 1.87, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .18),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Snatch_from_Blocks': Motion(
    start: Pose(
      hip: Vector2(-.3, .62),
      lean: 54,
      hand: Vector3(.1, .37, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .76),
        lean: 40,
        hand: Vector3(.12, .62, .46),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.15, 1.16, .46),
        elbow: Vector3(-.2, .4, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.04, .9),
        lean: 3,
        hand: Vector3(.26, 1.52, .44),
        elbow: Vector3(-.1, 0, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.22, .45),
        lean: 24,
        hand: Vector3(0, 1.34, .42),
        elbow: Vector3(-.2, -.3, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .4),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.02, 1.87, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .18),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    matWidth: 1.7,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.1, .08, .64 * side),
          Vector3(.4, .16, .24),
          Tone.frame,
          behind: false,
        );
      }
      stage.barbell(body.rightHand);
    },
  ),
  'Power_Snatch_from_Blocks': Motion(
    start: Pose(
      hip: Vector2(-.3, .62),
      lean: 54,
      hand: Vector3(.1, .37, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .76),
        lean: 40,
        hand: Vector3(.12, .62, .46),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.15, 1.16, .46),
        elbow: Vector3(-.2, .4, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.04, .9),
        lean: 3,
        hand: Vector3(.26, 1.52, .44),
        elbow: Vector3(-.1, 0, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.1, .78),
        lean: 8,
        hand: Vector3(0, 1.72, .42),
        elbow: Vector3(-.2, -.3, 1),
        ankle: Vector3(0, .09, .18),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.02, 1.87, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .18),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    matWidth: 1.7,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.1, .08, .64 * side),
          Vector3(.4, .16, .24),
          Tone.frame,
          behind: false,
        );
      }
      stage.barbell(body.rightHand);
    },
  ),
  'Hang_Snatch': Motion(
    start: Pose(
      hip: Vector2(-.1, .89),
      lean: 24,
      hand: Vector3(.17, .81, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.15, 1.16, .46),
        elbow: Vector3(-.2, .4, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.04, .9),
        lean: 3,
        hand: Vector3(.26, 1.52, .44),
        elbow: Vector3(-.1, 0, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.22, .45),
        lean: 24,
        hand: Vector3(0, 1.34, .42),
        elbow: Vector3(-.2, -.3, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .4),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.02, 1.87, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .18),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Hang_Snatch_-_Below_Knees': Motion(
    start: Pose(
      hip: Vector2(-.24, .74),
      lean: 52,
      hand: Vector3(.1, .48, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .76),
        lean: 40,
        hand: Vector3(.12, .62, .46),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.15, 1.16, .46),
        elbow: Vector3(-.2, .4, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.04, .9),
        lean: 3,
        hand: Vector3(.26, 1.52, .44),
        elbow: Vector3(-.1, 0, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.22, .45),
        lean: 24,
        hand: Vector3(0, 1.34, .42),
        elbow: Vector3(-.2, -.3, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .4),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.02, 1.87, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .18),
      toes: 0,
    ),
    out: 'Pull, catch and stand up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Muscle_Snatch': Motion(
    start: Pose(
      hip: Vector2(-.1, .89),
      lean: 24,
      hand: Vector3(.17, .81, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.15, 1.16, .46),
        elbow: Vector3(-.2, .4, 1),
        ankle: Vector3(0, .11, .12),
        toes: -15,
      ),
      Pose(
        hip: Vector2(-.04, .9),
        lean: 3,
        hand: Vector3(.26, 1.52, .44),
        elbow: Vector3(-.1, 0, 1),
        ankle: Vector3(0, .09, .15),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.02, 1.87, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .18),
      toes: 0,
    ),
    out: 'Pull it overhead',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Snatch_Pull': Motion(
    start: Pose(
      hip: Vector2(-.32, .46),
      lean: 66,
      hand: Vector3(.09, .2, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .76),
        lean: 40,
        hand: Vector3(.12, .62, .46),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
      Pose(
        hip: Vector2(-.02, .93),
        lean: 8,
        hand: Vector3(.15, .9, .46),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .98),
      lean: -3,
      hand: Vector3(.15, 1.18, .46),
      elbow: Vector3(-.2, .5, 1),
      ankle: Vector3(0, .15, .12),
      toes: -25,
    ),
    out: 'Pull up fast',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Split_Clean': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 36,
        hand: Vector3(.1, .6, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.16, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(-.05, .88),
        lean: 4,
        hand: Vector3(.24, 1.26, .27),
        elbow: Vector3(.1, -.4, 1),
        ankle: Vector3(.1, .13, .12),
        toes: 0,
        left: Side(ankle: Vector3(-.1, .12, -.12), toes: -15),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .74),
      lean: 2,
      hand: Vector3(.16, 1.2, .25),
      elbow: Vector3(1, -.5, .5),
      ankle: Vector3(.36, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(-.42, .15, -.12), toes: -45),
    ),
    out: 'Pull and split under',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .65),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Split_Snatch': Motion(
    start: Pose(
      hip: Vector2(-.32, .46),
      lean: 66,
      hand: Vector3(.09, .2, .46),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .76),
        lean: 40,
        hand: Vector3(.12, .62, .46),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.15, 1.16, .46),
        elbow: Vector3(-.2, .4, 1),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(-.04, .9),
        lean: 3,
        hand: Vector3(.22, 1.5, .44),
        elbow: Vector3(-.1, 0, 1),
        ankle: Vector3(.1, .13, .12),
        toes: 0,
        left: Side(ankle: Vector3(-.1, .12, -.12), toes: -15),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .74),
      lean: 2,
      hand: Vector3(-.02, 1.66, .42),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(.36, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(-.42, .15, -.12), toes: -45),
    ),
    out: 'Pull and split under',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .65),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Power_Jerk': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.42, .26),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(.14, 1.32, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.1, 1.56, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(-.07, .84),
        lean: 3,
        hand: Vector3(0, 1.81, .27),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.92, .26),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
    ),
    out: 'Dip, drive and catch',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.45, .45),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Split_Jerk': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.42, .26),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(.14, 1.32, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.1, 1.56, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .76),
      lean: 0,
      hand: Vector3(0, 1.74, .27),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(.36, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(-.42, .15, -.12), toes: -45),
    ),
    out: 'Dip, drive and split',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .65),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Squat_Jerk': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.42, .26),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .18),
      knee: Vector3(1, 0, .35),
      toes: 0,
      left: Side(
        ankle: Vector3(0, .09, -.18),
        knee: Vector3(1, 0, -.35),
        toes: 0,
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(.14, 1.32, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .18),
        knee: Vector3(1, 0, .35),
        toes: 0,
        left: Side(
          ankle: Vector3(0, .09, -.18),
          knee: Vector3(1, 0, -.35),
          toes: 0,
        ),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.1, 1.56, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .18),
        knee: Vector3(1, 0, .35),
        toes: 0,
        left: Side(
          ankle: Vector3(0, .09, -.18),
          knee: Vector3(1, 0, -.35),
          toes: 0,
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(-.23, .45),
      lean: 22,
      hand: Vector3(-.02, 1.38, .32),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .18),
      knee: Vector3(1, 0, .35),
      toes: 0,
      left: Side(
        ankle: Vector3(0, .09, -.18),
        knee: Vector3(1, 0, -.35),
        toes: 0,
      ),
    ),
    out: 'Dip, drive and drop under',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Kettlebell_Hang_Clean': Motion(
    start: Pose(
      hip: Vector2(-.2, .84),
      lean: 42,
      hand: Vector3(.02, .62, .17),
      elbow: Vector3(-.8, .1, .6),
      ankle: Vector3(0, .09, .18),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(-.1, .85, -.36), elbow: Vector3(-1, .2, -.4)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.04, .92),
        lean: 6,
        hand: Vector3(.24, .98, .17),
        elbow: Vector3(-.7, -.3, .6),
        ankle: Vector3(0, .09, .18),
        knee: Vector3(1, 0, .3),
        left: Side(hand: Vector3(-.1, .85, -.36), elbow: Vector3(-1, .2, -.4)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(-.1, -1, .4),
      ankle: Vector3(0, .09, .18),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Clean to the shoulder',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.65, .5),
    gear: (stage, body) {
      final up = ((body.reach - 0.5) / 0.5).clamp(0.0, 1.0);
      for (final arm in body.arms.take(1)) {
        stage.kettlebell(
          arm.tip,
          Vector3(-.3 * up, -1 + .5 * up, .8 * up * arm.root.z.sign)
            ..normalize(),
        );
      }
    },
  ),
  'Kettlebell_Dead_Clean': Motion(
    start: Pose(
      hip: Vector2(-.3, .52),
      lean: 62,
      hand: Vector3(.06, .26, .1),
      elbow: Vector3(-.8, 0, .6),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .4),
      left: Side(hand: Vector3(.02, .6, -.34), elbow: Vector3(-1, .2, -.4)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 32,
        hand: Vector3(.14, .62, .14),
        elbow: Vector3(-.8, 0, .6),
        ankle: Vector3(0, .09, .22),
        knee: Vector3(1, 0, .4),
        left: Side(hand: Vector3(.02, .6, -.34), elbow: Vector3(-1, .2, -.4)),
      ),
      Pose(
        hip: Vector2(-.04, .92),
        lean: 6,
        hand: Vector3(.24, .98, .17),
        elbow: Vector3(-.7, -.3, .6),
        ankle: Vector3(0, .09, .22),
        knee: Vector3(1, 0, .4),
        left: Side(hand: Vector3(.02, .6, -.34), elbow: Vector3(-1, .2, -.4)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(-.1, -1, .4),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .4),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Clean to the shoulder',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.65, .5),
    gear: (stage, body) {
      final up = ((body.reach - 0.5) / 0.5).clamp(0.0, 1.0);
      for (final arm in body.arms.take(1)) {
        stage.kettlebell(
          arm.tip,
          Vector3(-.3 * up, -1 + .5 * up, .8 * up * arm.root.z.sign)
            ..normalize(),
        );
      }
    },
  ),
  'One-Arm_Open_Palm_Kettlebell_Clean': Motion(
    start: Pose(
      hip: Vector2(-.3, .52),
      lean: 62,
      hand: Vector3(.06, .26, .1),
      elbow: Vector3(-.8, 0, .6),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .4),
      left: Side(hand: Vector3(.02, .6, -.34), elbow: Vector3(-1, .2, -.4)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 32,
        hand: Vector3(.14, .62, .14),
        elbow: Vector3(-.8, 0, .6),
        ankle: Vector3(0, .09, .22),
        knee: Vector3(1, 0, .4),
        left: Side(hand: Vector3(.02, .6, -.34), elbow: Vector3(-1, .2, -.4)),
      ),
      Pose(
        hip: Vector2(-.04, .92),
        lean: 6,
        hand: Vector3(.24, .98, .17),
        elbow: Vector3(-.7, -.3, .6),
        ankle: Vector3(0, .09, .22),
        knee: Vector3(1, 0, .4),
        left: Side(hand: Vector3(.02, .6, -.34), elbow: Vector3(-1, .2, -.4)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.2, 1.34, .16),
      elbow: Vector3(-.1, -1, .4),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .4),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Flip it into the palm',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.65, .5),
    gear: (stage, body) {
      final up = ((body.reach - .45) / .45).clamp(0.0, 1.0);
      final angle = -1.57 + 3.14 * up;
      stage.kettlebell(
        body.rightHand,
        Vector3(1 - (angle.abs() / 1.57), angle / 1.57, 0)..normalize(),
      );
    },
  ),
  'Open_Palm_Kettlebell_Clean': Motion(
    start: Pose(
      hip: Vector2(-.3, .52),
      lean: 62,
      hand: Vector3(.08, .26, .05),
      elbow: Vector3(-.8, 0, .6),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .4),
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 32,
        hand: Vector3(.14, .62, .05),
        elbow: Vector3(-.8, 0, .6),
        ankle: Vector3(0, .09, .22),
        knee: Vector3(1, 0, .4),
      ),
      Pose(
        hip: Vector2(-.04, .92),
        lean: 6,
        hand: Vector3(.26, .98, .05),
        elbow: Vector3(-.7, -.3, .6),
        ankle: Vector3(0, .09, .22),
        knee: Vector3(1, 0, .4),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.22, 1.34, .06),
      elbow: Vector3(-.1, -1, .4),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .4),
    ),
    out: 'Flip it into the palms',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.65, .5),
    gear: (stage, body) {
      final up = ((body.reach - .45) / .45).clamp(0.0, 1.0);
      final angle = -1.57 + 3.14 * up;
      stage.kettlebell(
        body.hands,
        Vector3(1 - (angle.abs() / 1.57), angle / 1.57, 0)..normalize(),
      );
    },
  ),
  'Alternating_Hang_Clean': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.06, .88, .25),
      elbow: Vector3(-.8, .1, .6),
      ankle: Vector3(0, .09, .16),
      left: Side(
        hand: Vector3(0.14, 1.36, -0.15),
        elbow: Vector3(-0.1, -1, -0.4),
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(-.1, .88),
        lean: 20,
        hand: Vector3(.08, .74, .24),
        elbow: Vector3(-.8, .1, .6),
        ankle: Vector3(0, .09, .16),
        left: Side(
          hand: Vector3(0.12, 0.98, -0.22),
          elbow: Vector3(-0.7, -0.3, -0.6),
        ),
      ),
      Pose(
        hip: Vector2(-.03, .93),
        lean: 6,
        hand: Vector3(.24, 1.02, .18),
        elbow: Vector3(-.7, -.3, .6),
        ankle: Vector3(0, .09, .16),
        left: Side(
          hand: Vector3(0.06, 0.88, -0.25),
          elbow: Vector3(-0.8, 0.1, -0.6),
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(-.1, -1, .4),
      ankle: Vector3(0, .09, .16),
      left: Side(
        hand: Vector3(0.06, 0.88, -0.25),
        elbow: Vector3(-0.8, 0.1, -0.6),
      ),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: -35,
    mat: (-.5, .5),
    gear: (stage, body) {
      for (final arm in body.arms) {
        final up = ((arm.tip.y - 1.05) / .3).clamp(0.0, 1.0);
        stage.kettlebell(
          arm.tip,
          Vector3(-.3 * up, -1 + .5 * up, .8 * up * arm.root.z.sign)
            ..normalize(),
        );
      }
    },
  ),
  'Dumbbell_Clean': Motion(
    start: Pose(
      hip: Vector2(-.3, .52),
      lean: 62,
      hand: Vector3(.06, .24, .26),
      elbow: Vector3(-.8, 0, .6),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .4),
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 32,
        hand: Vector3(.08, .62, .27),
        elbow: Vector3(-.8, 0, .6),
        ankle: Vector3(0, .09, .22),
        knee: Vector3(1, 0, .4),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.14, 1.02, .27),
        elbow: Vector3(-.6, .2, .8),
        ankle: Vector3(0, .09, .22),
        knee: Vector3(1, 0, .4),
      ),
      Pose(
        hip: Vector2(-.06, .86),
        lean: 4,
        hand: Vector3(.22, 1.24, .25),
        elbow: Vector3(0, -.8, .8),
        ankle: Vector3(0, .09, .22),
        knee: Vector3(1, 0, .4),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.13, 1.42, .22),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .22),
      knee: Vector3(1, 0, .4),
    ),
    out: 'Clean to the shoulders',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.65, .5),
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Vertical_Swing': Motion(
    start: Pose(
      hip: Vector2(-.25, .76),
      lean: 58,
      hand: Vector3(-.08, .54, .05),
      elbow: Vector3(1, 0, .5),
      ankle: Vector3(0, .09, .22),
    ),
    steps: [
      Pose(
        hip: Vector2(-.09, .89),
        lean: 22,
        hand: Vector3(.38, .88, .05),
        elbow: Vector3(1, 0, .5),
        ankle: Vector3(0, .09, .22),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .95),
      lean: -2,
      hand: Vector3(.5, 1.55, .05),
      elbow: Vector3(1, 0, .5),
      ankle: Vector3(0, .12, .22),
      toes: -15,
    ),
    out: 'Swing up',
    back: 'Let it fall',
    liftsFirst: true,
    yaw: -35,
    mat: (-.6, .75),
    gear: (stage, body) {
      final arm = body.arms.first;
      final along = (arm.tip - arm.root)
        ..z = 0
        ..normalize();
      stage.dumbbell(body.hands + along * .06, along);
    },
  ),
  'Barbell_Walking_Lunge': Motion(
    start: Pose(
      hip: Vector2(-.2, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(-.2, .09, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(-.2, .09, -.1), toes: 0),
    ),
    steps: [
      Pose(
        hip: Vector2(-.05, .86),
        lean: 3,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(.2, .2, .1),
        handsHeld: true,
        left: Side(ankle: Vector3(-.2, .1, -.1), toes: -8),
      ),
      Pose(
        hip: Vector2(.22, .52),
        lean: 3,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(.6, .09, .1),
        handsHeld: true,
        left: Side(ankle: Vector3(-.25, .16, -.1), toes: -60),
      ),
      Pose(
        hip: Vector2(.56, .86),
        lean: 3,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(.66, .09, .1),
        handsHeld: true,
        left: Side(ankle: Vector3(.25, .24, -.1), toes: -20),
      ),
    ],
    end: Pose(
      hip: Vector2(.68, .94),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.68, .09, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(.68, .09, -.1), toes: 0),
    ),
    out: 'Step, lower and stand',
    back: 'Back again',
    liftsFirst: true,
    yaw: -30,
    mat: (-.65, 1.2),
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Bodyweight_Walking_Lunge': Motion(
    start: Pose(
      hip: Vector2(-.2, .94),
      lean: 3,
      hand: Vector3(.4, .08, .24),
      elbow: Vector3(0, -.7, 1),
      ankle: Vector3(-.2, .09, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(-.2, .09, -.1), toes: 0),
    ),
    steps: [
      Pose(
        hip: Vector2(-.05, .86),
        lean: 3,
        hand: Vector3(.4, .08, .24),
        elbow: Vector3(0, -.7, 1),
        ankle: Vector3(.2, .2, .1),
        handsHeld: true,
        left: Side(ankle: Vector3(-.2, .1, -.1), toes: -8),
      ),
      Pose(
        hip: Vector2(.22, .52),
        lean: 3,
        hand: Vector3(.4, .08, .24),
        elbow: Vector3(0, -.7, 1),
        ankle: Vector3(.6, .09, .1),
        handsHeld: true,
        left: Side(ankle: Vector3(-.25, .16, -.1), toes: -60),
      ),
      Pose(
        hip: Vector2(.56, .86),
        lean: 3,
        hand: Vector3(.4, .08, .24),
        elbow: Vector3(0, -.7, 1),
        ankle: Vector3(.66, .09, .1),
        handsHeld: true,
        left: Side(ankle: Vector3(.25, .24, -.1), toes: -20),
      ),
    ],
    end: Pose(
      hip: Vector2(.68, .94),
      lean: 3,
      hand: Vector3(.4, .08, .24),
      elbow: Vector3(0, -.7, 1),
      ankle: Vector3(.68, .09, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(.68, .09, -.1), toes: 0),
    ),
    out: 'Step, lower and stand',
    back: 'Back again',
    liftsFirst: true,
    yaw: -30,
    mat: (-.65, 1.2),
    gear: (stage, body) {},
  ),
  'Split_Squats': Motion(
    start: Pose(
      hip: Vector2(.03, .84),
      lean: 3,
      hand: Vector3(.4, .08, .24),
      elbow: Vector3(0, -.7, 1),
      ankle: Vector3(.4, .09, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(-.46, .16, -.1), toes: -60),
    ),
    end: Pose(
      hip: Vector2(.06, .5),
      lean: 3,
      hand: Vector3(.4, .08, .24),
      elbow: Vector3(0, -.7, 1),
      ankle: Vector3(.4, .09, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(-.46, .16, -.1), toes: -60),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -30,
    mat: (-.65, .75),
    gear: (stage, body) {},
  ),
  'Lunge_Sprint': Motion(
    start: Pose(
      hip: Vector2(.0, .55),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.4, .09, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(-.46, .16, -.1), toes: -60),
    ),
    end: Pose(
      hip: Vector2(0, .96),
      lean: 2,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.3, .2, .1),
      toes: -20,
      handsHeld: true,
      left: Side(ankle: Vector3(-.3, .26, -.1), toes: -60),
    ),
    out: 'Drive up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.65, .75),
    matWidth: 1.2,
    gear: (stage, body) {
      final bar = body.at(0, -.1, 0);
      stage
        ..smithRails(bar.x)
        ..barbell(bar);
    },
  ),
  'Elevated_Back_Lunge': Motion(
    start: Pose(
      hip: Vector2(0, 1.07),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .23, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(0, .23, -.1), toes: 0),
    ),
    steps: [
      Pose(
        hip: Vector2(-.1, .96),
        lean: 5,
        hand: Vector3(-.03, -.1, .36),
        elbow: Vector3(.6, -.5, .2),
        ankle: Vector3(0, .23, .1),
        handsHeld: true,
        left: Side(ankle: Vector3(-.42, .3, -.1), toes: -25),
      ),
    ],
    end: Pose(
      hip: Vector2(-.3, .58),
      lean: 8,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .23, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(-.8, .16, -.1), toes: -60),
    ),
    out: 'Step back and lower',
    back: 'Push back',
    yaw: -30,
    mat: (-1.05, .4),
    matWidth: 0.9,
    gear: (stage, body) => stage
      ..block(-.02, .14, deep: .4, width: .6)
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Barbell_Side_Split_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .84),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .45),
      knee: Vector3(1, 0, .8),
      handsHeld: true,
      left: Side(ankle: Vector3(0, .09, -.45), knee: Vector3(1, 0, -.4)),
    ),
    end: Pose(
      hip: Vector2(-.18, .56),
      lean: 18,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .45),
      knee: Vector3(1, 0, .8),
      aside: 0.27,
      handsHeld: true,
      left: Side(ankle: Vector3(0, .09, -.45), knee: Vector3(1, 0, -.4)),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -60,
    mat: (-.5, .5),
    matWidth: 1.5,
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Lunge_Pass_Through': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(.04, .88, .27),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .1),
      left: Side(ankle: Vector3(0, .09, -.1), toes: 0),
    ),
    end: Pose(
      hip: Vector2(.1, .54),
      lean: 10,
      hand: Vector3(.3, .4, .06),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.45, .09, .1),
      left: Side(
        ankle: Vector3(-.42, .16, -.1),
        toes: -60,
        hand: Vector3(.22, .4, -.2),
      ),
    ),
    ankleVia: Vector3(.25, .17, .1),
    out: 'Lunge and pass it under',
    back: 'Push back',
    yaw: -30,
    mat: (-.65, .75),
    gear: (stage, body) {
      stage.kettlebell(
        body.reach < .85
            ? body.rightHand
            : body.rightHand +
                  (body.arms.last.tip - body.rightHand) *
                      ((body.reach - .85) / .15),
      );
    },
  ),
  'Barbell_Step_Ups': Motion(
    start: Pose(
      hip: Vector2(.05, .9),
      lean: 12,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.38, .44, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(0, .09, -.1), toes: 0),
    ),
    end: Pose(
      hip: Vector2(.36, 1.29),
      lean: 2,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.38, .44, .1),
      handsHeld: true,
      left: Side(ankle: Vector3(.34, .68, -.1), toes: -15),
    ),
    out: 'Step up',
    back: 'Step down',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, .8),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..box(Vector3(.44, .175, 0), Vector3(.42, .35, .7), Tone.frame)
        ..barbell(body.at(0, -.1, 0));
    },
  ),
  'Standing_Barbell_Calf_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .96),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .13, .1),
      toes: 10,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(.04, 1.084),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.04, .25, .1),
      toes: -45,
      handsHeld: true,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    gear: (stage, body) {
      stage
        ..box(Vector3(.2, .04, 0), Vector3(.24, .08, .5), Tone.frame)
        ..barbell(body.at(0, -.1, 0));
    },
  ),
  'Rocking_Standing_Calf_Raise': Motion(
    start: Pose(
      hip: Vector2(-.03, .95),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(-.02, .1, .1),
      toes: 22,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(.04, 1.05),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.03, .2, .1),
      toes: -45,
      handsHeld: true,
    ),
    out: 'Rock onto the toes',
    back: 'Rock onto the heels',
    liftsFirst: true,
    yaw: 50,
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Smith_Machine_Calf_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .96),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .13, .1),
      toes: 10,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(.04, 1.084),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.04, .25, .1),
      toes: -45,
      handsHeld: true,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(0)
        ..box(Vector3(.2, .04, 0), Vector3(.24, .08, .5), Tone.frame)
        ..barbell(Vector3(0, body.at(0, -.1, 0).y, 0));
    },
  ),
  'Smith_Machine_Reverse_Calf_Raises': Motion(
    start: Pose(
      hip: Vector2(0, 1.02),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .17, .1),
      toes: -28,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(0, 1.02),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .17, .1),
      toes: 28,
      handsHeld: true,
    ),
    out: 'Lift the toes',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(0)
        ..box(Vector3(-.06, .04, 0), Vector3(.24, .08, .5), Tone.frame)
        ..barbell(Vector3(0, body.at(0, -.1, 0).y, 0));
    },
  ),
  'Calf_Raise_On_A_Dumbbell': Motion(
    start: Pose(
      hip: Vector2(0, .96),
      lean: 0,
      hand: Vector3(.5, 1.15, .18),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(0, .15, .1),
      toes: -5,
    ),
    end: Pose(
      hip: Vector2(.04, 1.09),
      lean: 0,
      hand: Vector3(.5, 1.2, .18),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(.04, .26, .1),
      toes: -45,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.35, .75),
    gear: (stage, body) {
      stage
        ..dumbbell(Vector3(.13, .07, 0), Vector3(0, 0, 1))
        ..box(
          Vector3(.56, .8, .18),
          Vector3(.07, 1.6, .07),
          Tone.frame,
          behind: false,
        )
        ..box(
          Vector3(.56, .8, -.18),
          Vector3(.07, 1.6, .07),
          Tone.frame,
          behind: false,
        );
    },
  ),
  'Barbell_Seated_Calf_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 2,
      hand: Vector3(.35, .69, .24),
      elbow: Vector3(-.3, -.3, 1),
      ankle: Vector3(.42, .15, .1),
      knee: Vector3(0, 1, .1),
      toes: 10,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 2,
      hand: Vector3(.36, .77, .24),
      elbow: Vector3(-.3, -.3, 1),
      ankle: Vector3(.443, .25, .1),
      knee: Vector3(0, 1, .1),
      toes: -35,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.35, .85),
    gear: (stage, body) {
      final knee = body.legs.first.joint;
      stage
        ..seat()
        ..box(Vector3(.6, .06, 0), Vector3(.2, .12, .4), Tone.frame)
        ..barbell(Vector3(knee.x - .06, knee.y + .09, 0));
    },
  ),
  'Dumbbell_Seated_One-Leg_Calf_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 2,
      hand: Vector3(.36, .7, .15),
      elbow: Vector3(-.3, -.3, 1),
      ankle: Vector3(.42, .15, .1),
      knee: Vector3(0, 1, .1),
      toes: 10,
      left: Side(
        ankle: Vector3(.36, .09, -.12),
        toes: 0,
        hand: Vector3(0, .5, -.26),
        elbow: Vector3(-1, 0, -.3),
      ),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 2,
      hand: Vector3(.37, .78, .15),
      elbow: Vector3(-.3, -.3, 1),
      ankle: Vector3(.443, .25, .1),
      knee: Vector3(0, 1, .1),
      toes: -35,
      left: Side(
        ankle: Vector3(.36, .09, -.12),
        toes: 0,
        hand: Vector3(0, .5, -.26),
        elbow: Vector3(-1, 0, -.3),
      ),
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.35, .85),
    gear: (stage, body) {
      final knee = body.legs.first.joint;
      stage
        ..seat()
        ..box(Vector3(.6, .06, .1), Vector3(.2, .12, .24), Tone.frame)
        ..dumbbell(knee + Vector3(-.05, .11, 0), Vector3(1, 0, 0));
    },
  ),
  'Calf_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -14,
      hand: Vector3(0, .5, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.77, .68, .1),
      knee: Vector3(.2, 1, 0),
      toes: 62,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -14,
      hand: Vector3(0, .5, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.81, .69, .1),
      knee: Vector3(.2, 1, 0),
      toes: 108,
    ),
    out: 'Push',
    back: 'Let back',
    liftsFirst: true,
    yaw: -30,
    mat: (-.45, 1.3),
    gear: (stage, body) {
      final foot = body.legs.first.tip;
      stage
        ..seat()
        ..backrest(body, .66)
        ..tower(1.12, 1.5)
        ..box(
          Vector3(.93, foot.y + .06, 0),
          Vector3(.05, .4, .46),
          Tone.steel,
          behind: false,
        );
    },
  ),
  'Single-Leg_Leg_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .6),
      lean: -12,
      hand: Vector3(0, .58, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.37, .175, .1),
      knee: Vector3(.5, 1, 0),
      left: Side(ankle: Vector3(.37, .175, -.1), toes: 0),
    ),
    end: Pose(
      hip: Vector2(0, .6),
      lean: -12,
      hand: Vector3(0, .58, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.855, .65, .1),
      knee: Vector3(.5, 1, 0),
      toes: 85,
      left: Side(ankle: Vector3(.37, .175, -.1), toes: 0),
    ),
    ankleVia: Vector3(.734, .3, .1),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, 1),
    gear: (stage, body) {
      stage
        ..box(Vector3(.1, .22, 0), Vector3(.12, .44, .24), Tone.frame)
        ..box(Vector3(.1, .465, 0), Vector3(.46, .07, .34), Tone.pad)
        ..backrest(body, .66);
      final ankle = body.legs.first.tip;
      final knee = body.legs.first.joint;
      final roll = ankle + body.toes * .085;
      stage
        ..rod(
          roll - Vector3(0, 0, .09),
          roll + Vector3(0, 0, .16),
          radius: .04,
          tone: Tone.pad,
        )
        ..rod(
          Vector3(knee.x, knee.y, .26),
          roll + Vector3(0, 0, .16),
          radius: .02,
          tone: Tone.frame,
        );
    },
  ),
  'Standing_Leg_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.42, 1.12, .2),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(-.05, .14, .1),
      knee: Vector3(1, -.1, 0),
      left: Side(ankle: Vector3(0, .09, -.1), toes: 0),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.42, 1.12, .2),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(-.4, .72, .1),
      knee: Vector3(1, -.1, 0),
      toes: -85,
      left: Side(ankle: Vector3(0, .09, -.1), toes: 0),
    ),
    ankleVia: Vector3(-.4, .32, .1),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 35,
    mat: (-.7, .75),
    gear: (stage, body) {
      final ankle = body.legs.first.tip;
      final knee = body.legs.first.joint;
      final roll =
          ankle - (ankle - knee).cross(Vector3(0, 0, 1)).normalized() * -.09;
      stage
        ..box(
          Vector3(.24, .72, 0),
          Vector3(.08, .5, .36),
          Tone.pad,
          behind: false,
        )
        ..tower(.55, 1.3)
        ..rod(Vector3(.5, 1.12, -.24), Vector3(.5, 1.12, .24), radius: .018)
        ..rod(
          roll - Vector3(0, 0, .1),
          roll + Vector3(0, 0, .16),
          radius: .04,
          tone: Tone.pad,
        )
        ..rod(
          Vector3(knee.x, knee.y, .26),
          roll + Vector3(0, 0, .16),
          radius: .02,
          tone: Tone.frame,
        )
        ..rod(
          Vector3(knee.x, knee.y, .26),
          Vector3(.5, .6, .16),
          radius: .02,
          tone: Tone.frame,
        );
    },
  ),
};
