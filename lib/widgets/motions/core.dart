import 'package:vector_math/vector_math_64.dart';

import '../lifter_body.dart';
import '../lifter_motion.dart';
import '../lifter_stage.dart';
import 'gear.dart';

final coreMotions = {
  'Plank': Motion(
    start: Pose(
      hip: Vector2(-.045, .29),
      lean: 82,
      hand: Vector3(.724, .05, .14),
      elbow: Vector3(-1, -1, 0),
      ankle: Vector3(-.88, .173, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(-.045, .3),
      lean: 82,
      hand: Vector3(.724, .05, .14),
      elbow: Vector3(-1, -1, 0),
      ankle: Vector3(-.88, .173, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Hold',
    back: 'Hold',
    yaw: -35,
    mat: (-1.05, .9),
    gear: (stage, body) {},
  ),
  'Crunches': Motion(
    start: Pose(
      hip: Vector2(.1, .11),
      lean: -90,
      hand: Vector3(-.2, .03, .15),
      elbow: Vector3(0, .1, 1),
      ankle: Vector3(.55, .09, .1),
      knee: Vector3(0, 1, .1),
      curl: 0,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(.1, .11),
      lean: -90,
      hand: Vector3(-.2, .03, .15),
      elbow: Vector3(0, .1, 1),
      ankle: Vector3(.55, .09, .1),
      knee: Vector3(0, 1, .1),
      curl: 38,
      handsHeld: true,
    ),
    out: 'Crunch',
    back: 'Lower',
    liftsFirst: true,
    yaw: 30,
    mat: (-.9, .8),
    gear: (stage, body) {},
  ),
  'Cable_Crunch': Motion(
    start: Pose(
      hip: Vector2(-.1, .5),
      lean: 8,
      hand: Vector3(-.2, .13, .08),
      elbow: Vector3(1, .5, .2),
      ankle: Vector3(-.45, .09, .1),
      knee: Vector3(1, -.5, 0),
      toes: 180,
      curl: 0,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.1, .5),
      lean: 38,
      hand: Vector3(-.2, .13, .08),
      elbow: Vector3(1, .5, .2),
      ankle: Vector3(-.45, .09, .1),
      knee: Vector3(1, -.5, 0),
      toes: 180,
      curl: 45,
      handsHeld: true,
    ),
    out: 'Crunch',
    back: 'Rise',
    liftsFirst: true,
    yaw: -20,
    mat: (-.75, 1),
    gear: (stage, body) {
      final middle = (body.arms.first.tip + body.arms.last.tip) * .5;
      final knot = middle + (Vector3(.76, 1.95, 0) - middle).normalized() * .16;
      stage.cable(.75, 1.95, [knot]);
      for (final arm in body.arms) {
        stage.rod(knot, arm.tip, tone: Tone.pad);
      }
    },
  ),
  'Hanging_Leg_Raise': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(.1, -1, .7),
      ankle: Vector3(.02, .28, .08),
      knee: Vector3(.6, .8, 0),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(-.04, 1.13),
      lean: -8,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(.1, -1, .7),
      ankle: Vector3(.78, 1.04, .08),
      knee: Vector3(.6, .8, 0),
      toes: 40,
    ),
    ankleVia: Vector3(.57, .53, .08),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Ab_Roller': Motion(
    start: Pose(
      hip: Vector2(-.12, .51),
      lean: 65,
      hand: Vector3(.38, .14, .11),
      elbow: Vector3(-.3, .5, 1),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.9, 0),
      toes: 180,
    ),
    end: Pose(
      hip: Vector2(.2, .4),
      lean: 82,
      hand: Vector3(1.15, .14, .11),
      elbow: Vector3(-.3, .5, 1),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.9, 0),
      toes: 180,
    ),
    out: 'Roll out',
    back: 'Pull back',
    yaw: -35,
    mat: (-.75, 1.35),
    gear: (stage, body) {
      final wheel = Vector3(body.rightHand.x, body.rightHand.y, 0);
      stage
        ..rod(wheel - Vector3(0, 0, .17), wheel + Vector3(0, 0, .17))
        ..disc(wheel, .12, .05);
    },
  ),
  'Russian_Twist': Motion(
    start: Pose(
      hip: Vector2(0, .12),
      lean: -35,
      hand: Vector3(.2, .36, .03),
      elbow: Vector3(1, 0, .6),
      ankle: Vector3(.55, .16, .08),
      knee: Vector3(0, 1, .1),
      twist: -45,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(0, .12),
      lean: -35,
      hand: Vector3(.2, .36, .03),
      elbow: Vector3(1, 0, .6),
      ankle: Vector3(.55, .16, .08),
      knee: Vector3(0, 1, .1),
      twist: 45,
      handsHeld: true,
    ),
    out: 'Twist right',
    back: 'Twist left',
    yaw: -55,
    mat: (-.6, .8),
    gear: (stage, body) {},
  ),
};
