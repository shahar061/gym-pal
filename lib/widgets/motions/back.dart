import 'package:vector_math/vector_math_64.dart';

import '../lifter_body.dart';
import '../lifter_motion.dart';
import '../lifter_stage.dart';
import 'gear.dart';

final backMotions = {
  'Pullups': Motion(
    start: Pose(
      hip: Vector2(0, 1.14),
      lean: 0,
      hand: Vector3(0, 2.15, .36),
      elbow: Vector3(.1, -1, .7),
      ankle: Vector3(-.3, .52, .1),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(-.03, 1.46),
      lean: -12,
      hand: Vector3(0, 2.15, .36),
      elbow: Vector3(.1, -1, .7),
      ankle: Vector3(-.33, .84, .1),
      toes: -60,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Bent_Over_Barbell_Row': Motion(
    start: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.27, .58, .25),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.05, .8, .27),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.4, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Wide-Grip_Lat_Pulldown': Motion(
    start: Pose(
      hip: Vector2(-.05, .55),
      lean: -10,
      hand: Vector3(.04, 1.5, .4),
      elbow: Vector3(-.2, -1, .4),
      ankle: Vector3(.36, .09, .14),
    ),
    end: Pose(
      hip: Vector2(-.05, .55),
      lean: -20,
      hand: Vector3(-.02, 1.08, .42),
      elbow: Vector3(-.2, -1, .4),
      ankle: Vector3(.36, .09, .14),
    ),
    out: 'Pull down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 130,
    mat: (-.35, .85),
    gear: (stage, body) {
      final hand = Vector3(body.rightHand.x, body.rightHand.y, 0);
      stage
        ..box(Vector3(0, .2, 0), Vector3(.1, .4, .12), Tone.frame)
        ..box(Vector3(0, .41, 0), Vector3(.36, .07, .34), Tone.pad)
        ..cable(.62, 2.05, [hand], arm: .6)
        ..rod(
          hand - Vector3(0, 0, .55),
          hand + Vector3(0, 0, .55),
          radius: .014,
        );
    },
  ),
  'Chin-Up': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.15, .2),
      elbow: Vector3(.6, -1, .1),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(-.05, 1.46),
      lean: -12,
      hand: Vector3(0, 2.15, .2),
      elbow: Vector3(.6, -1, .1),
      ankle: Vector3(-.35, .84, .1),
      toes: -60,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'One-Arm_Dumbbell_Row': Motion(
    start: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(.28, .44, .22),
      elbow: Vector3(-1, .6, .2),
      ankle: Vector3(-.15, .09, .16),
      left: Side(
        hand: Vector3(.3, .43, -.2),
        elbow: Vector3(-1, 0, -.2),
        ankle: Vector3(-.56, .47, -.12),
        knee: Vector3(.5, -1, 0),
        toes: 180,
      ),
    ),
    end: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(.02, .8, .25),
      elbow: Vector3(-1, .6, .2),
      ankle: Vector3(-.15, .09, .16),
      left: Side(
        hand: Vector3(.3, .43, -.2),
        elbow: Vector3(-1, 0, -.2),
        ankle: Vector3(-.56, .47, -.12),
        knee: Vector3(.5, -1, 0),
        toes: 180,
      ),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 35,
    mat: (-.75, .75),
    matWidth: 0.95,
    gear: (stage, body) {
      stage
        ..box(Vector3(-.4, .16, -.2), Vector3(.08, .32, .22), Tone.frame)
        ..box(Vector3(.4, .16, -.2), Vector3(.08, .32, .22), Tone.frame)
        ..box(Vector3(0, .35, -.2), Vector3(1.1, .07, .28), Tone.pad)
        ..dumbbells(body, Vector3(1, 0, 0), false);
    },
  ),
  'Seated_Cable_Rows': Motion(
    start: Pose(
      hip: Vector2(-.1, .45),
      lean: 12,
      hand: Vector3(.5, .8, .06),
      elbow: Vector3(-1, -.3, .1),
      ankle: Vector3(.62, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 75,
    ),
    end: Pose(
      hip: Vector2(-.1, .45),
      lean: -6,
      hand: Vector3(.07, .7, .1),
      elbow: Vector3(-1, -.3, .1),
      ankle: Vector3(.62, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 75,
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, 1.2),
    gear: (stage, body) {
      stage
        ..box(Vector3(-.08, .14, 0), Vector3(.1, .28, .2), Tone.frame)
        ..box(Vector3(-.05, .31, 0), Vector3(.5, .07, .3), Tone.pad)
        ..box(
          Vector3(.74, .36, 0),
          Vector3(.05, .3, .42),
          Tone.frame,
          behind: false,
        )
        ..cable(.95, .72, [
          Vector3(body.rightHand.x, body.rightHand.y, 0),
        ], tall: 1.5)
        ..rod(body.arms.first.tip, body.arms.last.tip, radius: .014);
    },
  ),
  'T-Bar_Row_with_Handle': Motion(
    start: Pose(
      hip: Vector2(-.2, .85),
      lean: 50,
      hand: Vector3(.25, .63, .07),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .2),
    ),
    end: Pose(
      hip: Vector2(-.2, .85),
      lean: 50,
      hand: Vector3(.16, .85, .08),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .2),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-1.1, .7),
    gear: (stage, body) {
      final hand = Vector3(body.rightHand.x, body.rightHand.y, 0);
      final foot = Vector3(-1, .05, 0);
      final along = (hand - foot).normalized();
      stage
        ..rod(foot, hand + along * .34, radius: .016)
        ..rod(body.arms.first.tip, body.arms.last.tip, radius: .014)
        ..disc(hand + along * .24, .18, .05, axis: along);
    },
  ),
  'Straight-Arm_Pulldown': Motion(
    start: Pose(
      hip: Vector2(-.08, .94),
      lean: 15,
      hand: Vector3(.55, 1.62, .15),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.08, .94),
      lean: 15,
      hand: Vector3(.16, .9, .15),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.53, 1.2, .15),
    out: 'Push down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 125,
    mat: (-.4, 1),
    gear: (stage, body) {
      final hand = Vector3(body.rightHand.x, body.rightHand.y, 0);
      stage
        ..cable(.75, 2.02, [hand])
        ..rod(
          hand - Vector3(0, 0, .25),
          hand + Vector3(0, 0, .25),
          radius: .014,
        );
    },
  ),
  'Barbell_Shrug': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .9, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .98, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0.085,
    ),
    out: 'Shrug',
    back: 'Lower',
    liftsFirst: true,
    yaw: 140,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Dumbbell_Shrug': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, .9, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, .98, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0.085,
    ),
    out: 'Shrug',
    back: 'Lower',
    liftsFirst: true,
    yaw: 140,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Hyperextensions_Back_Extensions': Motion(
    start: Pose(
      hip: Vector2(0, .85),
      lean: 125,
      hand: Vector3(.12, .13, -.07),
      elbow: Vector3(1, .3, .5),
      ankle: Vector3(-.6, .25, .1),
      knee: Vector3(.7, -.7, .1),
      toes: -45,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(0, .85),
      lean: 45,
      hand: Vector3(.12, .13, -.07),
      elbow: Vector3(1, .3, .5),
      ankle: Vector3(-.6, .25, .1),
      knee: Vector3(.7, -.7, .1),
      toes: -45,
      handsHeld: true,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 25,
    mat: (-.9, .75),
    gear: (stage, body) {
      stage
        ..box(Vector3(.05, .3, 0), Vector3(.09, .6, .1), Tone.frame)
        ..box(Vector3(-.25, .03, 0), Vector3(1, .06, .1), Tone.frame)
        ..box(Vector3(.0, .65, 0), Vector3(.3, .08, .34), Tone.pad, angle: 45)
        ..box(
          Vector3(-.66, .13, 0),
          Vector3(.05, .2, .4),
          Tone.frame,
          angle: 45,
        )
        ..rod(
          Vector3(-.64, .36, -.2),
          Vector3(-.64, .36, .2),
          radius: .04,
          tone: Tone.pad,
        );
    },
  ),
};
