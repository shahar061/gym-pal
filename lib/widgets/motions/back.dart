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
  'Rack_Pulls': Motion(
    start: Pose(
      hip: Vector2(-.22, .76),
      lean: 45,
      hand: Vector3(.12, .55, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.11, .91, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.12, .265, .48 * side),
          Vector3(.3, .53, .1),
          Tone.frame,
          behind: false,
        );
      }
      stage.barbell(body.rightHand);
    },
  ),
  'Reverse_Grip_Bent-Over_Rows': Motion(
    start: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.27, .56, .19),
      elbow: Vector3(-1, .5, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.0, .78, .19),
      elbow: Vector3(-1, .5, 0),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.4, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Bent_Over_Two-Dumbbell_Row': Motion(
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
      hand: Vector3(.05, .82, .3),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.4, .5),
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'V-Bar_Pulldown': Motion(
    start: Pose(
      hip: Vector2(-.05, .55),
      lean: -8,
      hand: Vector3(.08, 1.52, .06),
      elbow: Vector3(.5, -1, .2),
      ankle: Vector3(.36, .09, .14),
    ),
    end: Pose(
      hip: Vector2(-.05, .55),
      lean: -22,
      hand: Vector3(.02, 1.1, .06),
      elbow: Vector3(.5, -1, .2),
      ankle: Vector3(.36, .09, .14),
    ),
    out: 'Pull down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 130,
    mat: (-.35, .85),
    gear: (stage, body) {
      final top = body.hands + Vector3(0, .1, 0);
      stage
        ..box(Vector3(0, .2, 0), Vector3(.1, .4, .12), Tone.frame)
        ..box(Vector3(0, .41, 0), Vector3(.36, .07, .34), Tone.pad)
        ..cable(.62, 2.05, [top], arm: .55)
        ..rope(body, top);
    },
  ),
  'Close-Grip_Front_Lat_Pulldown': Motion(
    start: Pose(
      hip: Vector2(-.05, .55),
      lean: -8,
      hand: Vector3(.08, 1.52, .15),
      elbow: Vector3(.2, -1, .4),
      ankle: Vector3(.36, .09, .14),
    ),
    end: Pose(
      hip: Vector2(-.05, .55),
      lean: -20,
      hand: Vector3(.02, 1.09, .15),
      elbow: Vector3(.2, -1, .4),
      ankle: Vector3(.36, .09, .14),
    ),
    out: 'Pull down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 130,
    mat: (-.35, .85),
    gear: (stage, body) {
      stage
        ..box(Vector3(0, .2, 0), Vector3(.1, .4, .12), Tone.frame)
        ..box(Vector3(0, .41, 0), Vector3(.36, .07, .34), Tone.pad)
        ..cable(.62, 2.05, [body.hands], arm: .55)
        ..handle(body.hands, .45);
    },
  ),
  'Underhand_Cable_Pulldowns': Motion(
    start: Pose(
      hip: Vector2(-.05, .55),
      lean: -8,
      hand: Vector3(.08, 1.52, .22),
      elbow: Vector3(.5, -1, .2),
      ankle: Vector3(.36, .09, .14),
    ),
    end: Pose(
      hip: Vector2(-.05, .55),
      lean: -18,
      hand: Vector3(.04, 1.07, .22),
      elbow: Vector3(.5, -1, .2),
      ankle: Vector3(.36, .09, .14),
    ),
    out: 'Pull down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 130,
    mat: (-.35, .85),
    gear: (stage, body) {
      stage
        ..box(Vector3(0, .2, 0), Vector3(.1, .4, .12), Tone.frame)
        ..box(Vector3(0, .41, 0), Vector3(.36, .07, .34), Tone.pad)
        ..cable(.62, 2.05, [body.hands], arm: .55)
        ..handle(body.hands, .4);
    },
  ),
  'Inverted_Row': Motion(
    start: Pose(
      hip: Vector2(.367, .305),
      lean: -75.5,
      hand: Vector3(0, .95, .3),
      elbow: Vector3(.3, -1, .6),
      ankle: Vector3(1.2, .09, .1),
      knee: Vector3(0, 1, .1),
      toes: 75,
    ),
    end: Pose(
      hip: Vector2(.475, .552),
      lean: -57.5,
      hand: Vector3(0, .95, .3),
      elbow: Vector3(.3, -1, .6),
      ankle: Vector3(1.2, .09, .1),
      knee: Vector3(0, 1, .1),
      toes: 75,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.45, 1.4),
    matWidth: 0.9,
    gear: (stage, body) {
      stage.rod(Vector3(0, .95, -.62), Vector3(0, .95, .62), radius: .018);
      for (final side in [1.0, -1.0]) {
        stage
          ..box(
            Vector3(0, .55, .6 * side),
            Vector3(.06, 1.1, .06),
            Tone.frame,
            behind: false,
          )
          ..box(Vector3(0, .03, .6 * side), Vector3(.5, .06, .08), Tone.frame);
      }
    },
  ),
  'Leverage_Iso_Row': Motion(
    start: Pose(
      hip: Vector2(-.03, .53),
      lean: 5,
      hand: Vector3(.5, .92, .2),
      elbow: Vector3(-1, -.4, .3),
      ankle: Vector3(.3, .09, .2),
    ),
    end: Pose(
      hip: Vector2(-.03, .53),
      lean: 5,
      hand: Vector3(.1, .84, .24),
      elbow: Vector3(-1, -.4, .3),
      ankle: Vector3(.3, .09, .2),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 125,
    mat: (-.35, 1.05),
    gear: (stage, body) {
      stage
        ..seat()
        ..tower(.85, 1.5)
        ..box(
          Vector3(.2, .85, 0),
          Vector3(.07, .36, .24),
          Tone.pad,
          depth: stage.depthOf(body.front) < 0
              ? null
              : stage.depthOf(body.at(.2, 0, 0)) + .12,
          behind: true,
        );
      for (final arm in body.arms) {
        final hand = arm.tip;
        stage
          ..rod(
            Vector3(.8, 1.4, hand.z),
            hand + Vector3(0, .08, 0),
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(hand + Vector3(0, .08, 0), hand - Vector3(0, .08, 0));
      }
    },
  ),
  'Rope_Straight-Arm_Pulldown': Motion(
    start: Pose(
      hip: Vector2(-.08, .94),
      lean: 15,
      hand: Vector3(.52, 1.56, .1),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.08, .94),
      lean: 15,
      hand: Vector3(.12, .9, .22),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.52, 1.18, .16),
    out: 'Push down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 125,
    mat: (-.4, 1),
    gear: (stage, body) {
      final knot = body.hands + Vector3(.05, .16, 0);
      stage
        ..cable(.75, 2.02, [knot])
        ..rope(body, knot);
    },
  ),
  'Dumbbell_Incline_Row': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.22, .42, .24),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(0, .72, .3),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-.85, .6),
    gear: (stage, body) {
      stage
        ..chestPad(body)
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Two-Arm_Kettlebell_Row': Motion(
    start: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.27, .6, .22),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.03, .84, .27),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.4, .5),
    gear: (stage, body) => stage.kettlebells(body),
  ),
  'Alternating_Kettlebell_Row': Motion(
    start: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.27, .6, .22),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.03, .84, -.27)),
    ),
    end: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.03, .84, .27),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.27, .6, -.22)),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: 50,
    mat: (-.4, .5),
    gear: (stage, body) => stage.kettlebells(body),
  ),
  'One-Arm_Kettlebell_Row': Motion(
    start: Pose(
      hip: Vector2(-.2, .8),
      lean: 60,
      hand: Vector3(.27, .6, .22),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(-.45, .15, .14),
      toes: -35,
      left: Side(
        hand: Vector3(.22, .62, -.12),
        elbow: Vector3(-1, 0, -.6),
        ankle: Vector3(.12, .09, -.12),
        toes: 0,
      ),
    ),
    end: Pose(
      hip: Vector2(-.2, .8),
      lean: 60,
      hand: Vector3(.02, .82, .27),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(-.45, .15, .14),
      toes: -35,
      left: Side(
        hand: Vector3(.22, .62, -.12),
        elbow: Vector3(-1, 0, -.6),
        ankle: Vector3(.12, .09, -.12),
        toes: 0,
      ),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 45,
    mat: (-.7, .5),
    gear: (stage, body) => stage.kettlebells(body, left: false),
  ),
  'Bent_Over_Two-Dumbbell_Row_With_Palms_In': Motion(
    start: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.27, .58, .22),
      elbow: Vector3(-1, .6, .1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.03, .82, .25),
      elbow: Vector3(-1, .6, .1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.4, .5),
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Alternating_Renegade_Row': Motion(
    start: Pose(
      hip: Vector2(-.02, .5),
      lean: 67.5,
      hand: Vector3(.46, .19, .2),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .24),
      knee: Vector3(0, -1, .1),
      toes: -75,
      left: Side(hand: Vector3(.14, .5, -.24), elbow: Vector3(-1, .8, -.2)),
    ),
    end: Pose(
      hip: Vector2(-.02, .5),
      lean: 67.5,
      hand: Vector3(.14, .5, .24),
      elbow: Vector3(-1, .8, .2),
      ankle: Vector3(-.8, .17, .24),
      knee: Vector3(0, -1, .1),
      toes: -75,
      left: Side(hand: Vector3(.46, .19, -.2), elbow: Vector3(-1, .3, -.6)),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: -35,
    mat: (-.95, .85),
    gear: (stage, body) => stage.kettlebells(body),
  ),
  'Axle_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.11, .91, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.16, .55, .25),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, .5),
    gear: (stage, body) => stage.barbell(body.rightHand, radius: .027),
  ),
  'Deadlift_with_Bands': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.11, .91, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.16, .55, .25),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..ties(body.rightHand)
        ..barbell(body.rightHand);
    },
  ),
  'Deadlift_with_Chains': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.11, .91, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.16, .55, .25),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..ties(body.rightHand, chains: true)
        ..barbell(body.rightHand);
    },
  ),
  'Reverse_Band_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.11, .91, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.16, .55, .25),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..ties(body.rightHand, up: true)
        ..barbell(body.rightHand);
    },
  ),
  'Deficit_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.33, .56),
      lean: 68,
      hand: Vector3(.1, .2, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .19, .12),
    ),
    end: Pose(
      hip: Vector2(0, 1.04),
      lean: 0,
      hand: Vector3(.11, 1.01, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .19, .12),
    ),
    handVia: Vector3(.17, .6, .25),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, .5),
    gear: (stage, body) {
      stage
        ..block(.04, .1, width: .6)
        ..barbell(body.rightHand);
    },
  ),
  'Rack_Pull_with_Bands': Motion(
    start: Pose(
      hip: Vector2(-.22, .76),
      lean: 45,
      hand: Vector3(.12, .55, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.11, .91, .25),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, .5),
    matWidth: 1.2,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.12, .265, .42 * side),
          Vector3(.3, .53, .1),
          Tone.frame,
          behind: false,
        );
      }
      stage
        ..ties(body.rightHand)
        ..barbell(body.rightHand);
    },
  ),
  'Barbell_Shrug_Behind_The_Back': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.13, .89, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.13, .975, .26),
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
  'Smith_Machine_Behind_the_Back_Shrug': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.13, .89, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.13, .975, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0.085,
    ),
    out: 'Shrug',
    back: 'Lower',
    liftsFirst: true,
    yaw: 140,
    mat: (-.55, .4),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(-.13)
        ..barbell(body.rightHand);
    },
  ),
  'Clean_Shrug': Motion(
    start: Pose(
      hip: Vector2(-.1, .9),
      lean: 20,
      hand: Vector3(.17, .82, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0,
    ),
    end: Pose(
      hip: Vector2(-.1, .9),
      lean: 20,
      hand: Vector3(.17, .9, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0.085,
    ),
    out: 'Shrug',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Snatch_Shrug': Motion(
    start: Pose(
      hip: Vector2(-.1, .9),
      lean: 20,
      hand: Vector3(.17, .92, .48),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0,
    ),
    end: Pose(
      hip: Vector2(-.1, .9),
      lean: 20,
      hand: Vector3(.17, 1, .48),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0.085,
    ),
    out: 'Shrug',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    gear: (stage, body) => stage.barbell(body.rightHand, half: .96),
  ),
  'Cable_Shrugs': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, .9, .2),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, .98, .2),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0.085,
    ),
    out: 'Shrug',
    back: 'Lower',
    liftsFirst: true,
    yaw: 140,
    mat: (-.35, .9),
    gear: (stage, body) => stage
      ..cable(.6, .15, [body.hands], tall: 1.6)
      ..handle(body.hands, .3),
  ),
  'Leverage_Shrug': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, .9, .3),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, .98, .3),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0.085,
    ),
    out: 'Shrug',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.95, .55),
    matWidth: 1.1,
    gear: (stage, body) {
      stage.tower(-.75, 1.2);
      for (final arm in body.arms) {
        final hand = arm.tip;
        final z = hand.z + .1 * hand.z.sign;
        stage
          ..rod(
            Vector3(-.7, .9, z),
            Vector3(.35, hand.y, z),
            radius: .022,
            tone: Tone.frame,
          )
          ..rod(hand, Vector3(hand.x, hand.y, z), radius: .016)
          ..disc(Vector3(.3, hand.y, z + .06 * hand.z.sign), .17, .05);
      }
      stage.rod(
        Vector3(-.7, .9, -.4),
        Vector3(-.7, .9, .4),
        radius: .025,
        tone: Tone.frame,
      );
    },
  ),
  'Calf-Machine_Shoulder_Shrug': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, .88, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, .965, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      shrug: 0.085,
    ),
    out: 'Shrug',
    back: 'Lower',
    liftsFirst: true,
    yaw: 55,
    mat: (-.3, .8),
    gear: (stage, body) => stage.shoulderPads(body),
  ),
  'Bent_Over_Two-Arm_Long_Bar_Row': Motion(
    start: Pose(
      hip: Vector2(-.22, .82),
      lean: 62,
      hand: Vector3(.28, .56, .05),
      elbow: Vector3(-1, .5, .4),
      ankle: Vector3(0, .09, .2),
    ),
    end: Pose(
      hip: Vector2(-.22, .82),
      lean: 62,
      hand: Vector3(.1, .8, .05),
      elbow: Vector3(-1, .5, .4),
      ankle: Vector3(0, .09, .2),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-1.1, .7),
    gear: (stage, body) => stage.landmine(body.hands),
  ),
  'Bent_Over_One-Arm_Long_Bar_Row': Motion(
    start: Pose(
      hip: Vector2(-.22, .82),
      lean: 62,
      hand: Vector3(.28, .56, .12),
      elbow: Vector3(-1, .6, .1),
      ankle: Vector3(0, .09, .2),
      left: Side(hand: Vector3(.12, .6, -.16), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(-.22, .82),
      lean: 62,
      hand: Vector3(.06, .8, .14),
      elbow: Vector3(-1, .6, .1),
      ankle: Vector3(0, .09, .2),
      left: Side(hand: Vector3(.12, .6, -.16), elbow: Vector3(-1, 0, -.6)),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-1.1, .7),
    gear: (stage, body) =>
        stage.landmine(Vector3(body.rightHand.x, body.rightHand.y, .14)),
  ),
  'One-Arm_Long_Bar_Row': Motion(
    start: Pose(
      hip: Vector2(-.22, .82),
      lean: 50,
      hand: Vector3(.27, .62, .3),
      elbow: Vector3(-1, .6, .2),
      ankle: Vector3(0, .09, .2),
      left: Side(hand: Vector3(.12, .64, -.16), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(-.22, .82),
      lean: 50,
      hand: Vector3(.03, .86, .3),
      elbow: Vector3(-1, .6, .2),
      ankle: Vector3(0, .09, .2),
      left: Side(hand: Vector3(.12, .64, -.16), elbow: Vector3(-1, 0, -.6)),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 45,
    mat: (-1.1, .7),
    matWidth: 0.9,
    gear: (stage, body) {
      final hand = body.rightHand;
      final foot = Vector3(-1, .05, .3);
      final along = (hand - foot).normalized();
      stage
        ..rod(foot, hand + along * .3, radius: .016)
        ..disc(hand + along * .2, .16, .05, axis: along);
    },
  ),
  'Lying_T-Bar_Row': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.24, .41, .24),
      elbow: Vector3(-1, .5, .5),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.04, .68, .28),
      elbow: Vector3(-1, .5, .5),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-.95, .7),
    matWidth: 0.9,
    gear: (stage, body) {
      stage.chestPad(body);
      final hand = body.hands;
      final foot = Vector3(-.75, .2, 0);
      final along = (hand - foot).normalized();
      stage
        ..rod(foot, hand + along * .3, radius: .02, tone: Tone.frame)
        ..rod(body.arms.first.tip, body.arms.last.tip, radius: .014)
        ..disc(hand + along * .24, .16, .05, axis: along);
    },
  ),
  'Atlas_Stones': Motion(
    start: Pose(
      hip: Vector2(-.3, .5),
      lean: 78,
      hand: Vector3(.22, .16, .17),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .09, .3),
      knee: Vector3(1, 0, .5),
    ),
    steps: [
      Pose(
        hip: Vector2(-.36, .52),
        lean: 48,
        hand: Vector3(.17, .6, .17),
        elbow: Vector3(-.4, 0, 1),
        ankle: Vector3(0, .09, .24),
        knee: Vector3(1, 0, .5),
      ),
      Pose(
        hip: Vector2(-.12, .8),
        lean: 20,
        hand: Vector3(.32, .92, .17),
        elbow: Vector3(-.4, 0, 1),
        ankle: Vector3(0, .09, .3),
        knee: Vector3(1, 0, .5),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .92),
      lean: -10,
      hand: Vector3(.34, 1.2, .16),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .09, .3),
      knee: Vector3(1, 0, .5),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.6, .75),
    matWidth: 0.9,
    gear: (stage, body) => stage.ball(
      body.hands + Vector3(.03 - .04 * body.reach, .07, 0),
      .2,
      Tone.frame,
    ),
  ),
  'Atlas_Stone_Trainer': Motion(
    start: Pose(
      hip: Vector2(-.3, .5),
      lean: 74,
      hand: Vector3(.2, .24, .1),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .09, .32),
      knee: Vector3(1, 0, .5),
    ),
    steps: [
      Pose(
        hip: Vector2(-.2, .7),
        lean: 40,
        hand: Vector3(.26, .62, .1),
        elbow: Vector3(-.4, 0, 1),
        ankle: Vector3(0, .09, .32),
        knee: Vector3(1, 0, .5),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .91),
      lean: -6,
      hand: Vector3(.3, 1.05, .1),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .09, .32),
      knee: Vector3(1, 0, .5),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.6, .7),
    matWidth: 0.9,
    gear: (stage, body) {
      final low = body.hands;
      stage
        ..toned([
          (low + Vector3(0, .14, 0), .07),
          (low - Vector3(0, .1, 0), .07),
        ], Tone.pad)
        ..disc(low - Vector3(0, .13, 0), .16, .05, axis: Vector3(0, 1, 0));
    },
  ),
  'Keg_Load': Motion(
    start: Pose(
      hip: Vector2(-.3, .5),
      lean: 72,
      hand: Vector3(.25, .24, .2),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .09, .24),
      knee: Vector3(1, 0, .4),
    ),
    steps: [
      Pose(
        hip: Vector2(-.15, .78),
        lean: 28,
        hand: Vector3(.28, .78, .2),
        elbow: Vector3(-.4, 0, 1),
        ankle: Vector3(0, .09, .24),
        knee: Vector3(1, 0, .4),
      ),
      Pose(
        hip: Vector2(0, .92),
        lean: -8,
        hand: Vector3(.32, 1.16, .2),
        elbow: Vector3(-.4, 0, 1),
        ankle: Vector3(0, .09, .24),
        knee: Vector3(1, 0, .4),
      ),
    ],
    end: Pose(
      hip: Vector2(.08, .92),
      lean: 12,
      hand: Vector3(.56, 1.13, .2),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .09, .24),
      knee: Vector3(1, 0, .4),
    ),
    out: 'Lift onto the platform',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.6, 1.15),
    matWidth: 0.9,
    gear: (stage, body) {
      stage.block(.85, .95, deep: .5);
      final keg = body.hands + Vector3(.03, .02, 0);
      stage.toned([
        (keg - Vector3(0, 0, .17), .15),
        (keg + Vector3(0, 0, .17), .15),
      ], Tone.steel);
    },
  ),
  'One_Arm_Lat_Pulldown': Motion(
    start: Pose(
      hip: Vector2(-.05, .55),
      lean: -8,
      hand: Vector3(.06, 1.52, .2),
      elbow: Vector3(.2, -1, .4),
      ankle: Vector3(.36, .09, .14),
      left: Side(hand: Vector3(.3, .62, -.14), elbow: Vector3(-.5, 0, -1)),
    ),
    end: Pose(
      hip: Vector2(-.05, .55),
      lean: -14,
      hand: Vector3(.04, 1.06, .26),
      elbow: Vector3(.2, -1, .4),
      ankle: Vector3(.36, .09, .14),
      left: Side(hand: Vector3(.3, .62, -.14), elbow: Vector3(-.5, 0, -1)),
    ),
    out: 'Pull down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 130,
    mat: (-.35, .85),
    gear: (stage, body) {
      final hand = body.rightHand;
      stage
        ..box(Vector3(0, .2, 0), Vector3(.1, .4, .12), Tone.frame)
        ..box(Vector3(0, .41, 0), Vector3(.36, .07, .34), Tone.pad)
        ..cable(.62, 2.05, [hand], arm: .55)
        ..rod(
          hand - Vector3(0, 0, .07),
          hand + Vector3(0, 0, .07),
          radius: .016,
        );
    },
  ),
  'Wide-Grip_Pulldown_Behind_The_Neck': Motion(
    start: Pose(
      hip: Vector2(-.05, .55),
      lean: 12,
      hand: Vector3(.04, 1.5, .4),
      elbow: Vector3(0, -1, .5),
      ankle: Vector3(.36, .09, .14),
      nod: 20,
    ),
    end: Pose(
      hip: Vector2(-.05, .55),
      lean: 12,
      hand: Vector3(-.03, 1.15, .42),
      elbow: Vector3(0, -1, .5),
      ankle: Vector3(.36, .09, .14),
      nod: 20,
    ),
    out: 'Pull down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 130,
    mat: (-.35, .85),
    gear: (stage, body) {
      stage
        ..box(Vector3(0, .2, 0), Vector3(.1, .4, .12), Tone.frame)
        ..box(Vector3(0, .41, 0), Vector3(.36, .07, .34), Tone.pad)
        ..cable(.62, 2.05, [body.hands], arm: .55)
        ..handle(body.hands, .55);
    },
  ),
  'Rocky_Pull-Ups_Pulldowns': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.15, .42),
      elbow: Vector3(0, -1, .5),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
    ),
    steps: [
      Pose(
        hip: Vector2(-.12, 1.4),
        lean: -12,
        hand: Vector3(0, 2.15, .42),
        elbow: Vector3(0, -1, .5),
        ankle: Vector3(-.42, .78, .1),
        toes: -60,
      ),
      Pose(
        hip: Vector2(-.02, 1.15),
        lean: 0,
        hand: Vector3(0, 2.15, .42),
        elbow: Vector3(0, -1, .5),
        ankle: Vector3(-.32, .53, .1),
        toes: -60,
      ),
    ],
    end: Pose(
      hip: Vector2(-.09, 1.36),
      lean: 10,
      hand: Vector3(0, 2.15, .42),
      elbow: Vector3(0, -1, .5),
      ankle: Vector3(-.38, .74, .1),
      toes: -60,
      nod: 20,
    ),
    out: 'Pull to the front, then behind',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Full_Range-Of-Motion_Lat_Pulldown': Motion(
    start: Pose(
      hip: Vector2(-.05, .55),
      lean: -8,
      hand: Vector3(.12, 1.5, -.06),
      elbow: Vector3(.5, -.6, 1),
      ankle: Vector3(.36, .09, .14),
    ),
    end: Pose(
      hip: Vector2(-.05, .55),
      lean: -6,
      hand: Vector3(0, .86, .4),
      elbow: Vector3(-.6, -1, .6),
      ankle: Vector3(.36, .09, .14),
    ),
    handVia: Vector3(.12, 1.24, .4),
    out: 'Pull down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 130,
    mat: (-.35, .7),
    matWidth: 2.3,
    gear: (stage, body) {
      stage
        ..box(Vector3(0, .2, 0), Vector3(.1, .4, .12), Tone.frame)
        ..box(Vector3(0, .41, 0), Vector3(.36, .07, .34), Tone.pad)
        ..towers(body, 1.95, x: .15, crossed: true);
    },
  ),
  'Elevated_Cable_Rows': Motion(
    start: Pose(
      hip: Vector2(-.1, .6),
      lean: 16,
      hand: Vector3(.48, .84, .06),
      elbow: Vector3(-1, -.3, .1),
      ankle: Vector3(.58, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 75,
    ),
    end: Pose(
      hip: Vector2(-.1, .6),
      lean: -4,
      hand: Vector3(.07, .84, .1),
      elbow: Vector3(-1, -.3, .1),
      ankle: Vector3(.58, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 75,
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, 1.2),
    gear: (stage, body) => stage
      ..box(
        Vector3(-.08, 0.21500000000000002, 0),
        Vector3(.1, 0.43000000000000005, .2),
        Tone.frame,
      )
      ..box(
        Vector3(-.05, 0.45999999999999996, 0),
        Vector3(.5, .07, .3),
        Tone.pad,
      )
      ..box(
        Vector3(.74, .36, 0),
        Vector3(.05, .3, .42),
        Tone.frame,
        behind: false,
      )
      ..cable(.95, .72, [body.hands], tall: 1.5)
      ..rod(body.arms.first.tip, body.arms.last.tip, radius: .014),
  ),
  'Seated_One-arm_Cable_Pulley_Rows': Motion(
    start: Pose(
      hip: Vector2(-.1, .45),
      lean: 12,
      hand: Vector3(.5, .78, .12),
      elbow: Vector3(-1, -.3, .1),
      ankle: Vector3(.62, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 75,
      left: Side(hand: Vector3(.1, .5, -.24), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(-.1, .45),
      lean: -4,
      hand: Vector3(.07, .7, .2),
      elbow: Vector3(-1, -.3, .1),
      ankle: Vector3(.62, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 75,
      left: Side(hand: Vector3(.1, .5, -.24), elbow: Vector3(-1, 0, -.6)),
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, 1.2),
    gear: (stage, body) => stage
      ..box(Vector3(-.08, 0.14, 0), Vector3(.1, 0.28, .2), Tone.frame)
      ..box(Vector3(-.05, 0.31, 0), Vector3(.5, .07, .3), Tone.pad)
      ..box(
        Vector3(.74, .36, 0),
        Vector3(.05, .3, .42),
        Tone.frame,
        behind: false,
      )
      ..cable(.95, .72, [body.rightHand], tall: 1.5),
  ),
  'Shotgun_Row': Motion(
    start: Pose(
      hip: Vector2(-.05, .82),
      lean: 18,
      hand: Vector3(.55, .96, .1),
      elbow: Vector3(-1, -.2, .1),
      ankle: Vector3(-.42, .15, .14),
      toes: -35,
      left: Side(
        hand: Vector3(.25, .72, -.14),
        elbow: Vector3(-1, 0, -.6),
        ankle: Vector3(.3, .09, -.12),
        toes: 0,
      ),
    ),
    end: Pose(
      hip: Vector2(-.05, .82),
      lean: 8,
      hand: Vector3(.08, .98, .24),
      elbow: Vector3(-1, -.2, .1),
      ankle: Vector3(-.42, .15, .14),
      toes: -35,
      left: Side(
        hand: Vector3(.25, .72, -.14),
        elbow: Vector3(-1, 0, -.6),
        ankle: Vector3(.3, .09, -.12),
        toes: 0,
      ),
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 40,
    mat: (-.7, 1.2),
    gear: (stage, body) => stage
      ..cable(.95, .3, [body.rightHand], tall: 1.6)
      ..rod(
        body.rightHand - Vector3(0, .06, 0),
        body.rightHand + Vector3(0, .06, 0),
        radius: .016,
      ),
  ),
  'Kneeling_High_Pulley_Row': Motion(
    start: Pose(
      hip: Vector2(-.1, .52),
      lean: 10,
      hand: Vector3(.42, 1.2, .08),
      elbow: Vector3(-.3, -.6, 1),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.6, .1),
      toes: 180,
    ),
    end: Pose(
      hip: Vector2(-.1, .52),
      lean: 0,
      hand: Vector3(.1, .94, .24),
      elbow: Vector3(-.3, -.6, 1),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.6, .1),
      toes: 180,
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 45,
    mat: (-.75, 1.05),
    gear: (stage, body) {
      final knot =
          body.hands + (Vector3(.8, 1.95, 0) - body.hands).normalized() * .15;
      stage
        ..cable(.8, 1.95, [knot])
        ..rope(body, knot);
    },
  ),
  'Kneeling_Single-Arm_High_Pulley_Row': Motion(
    start: Pose(
      hip: Vector2(-.1, .52),
      lean: 10,
      hand: Vector3(.42, 1.2, .14),
      elbow: Vector3(-.6, -.8, .3),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.6, .1),
      toes: 180,
      left: Side(hand: Vector3(-.08, .58, -.24), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(-.1, .52),
      lean: 0,
      hand: Vector3(.06, .88, .24),
      elbow: Vector3(-.6, -.8, .3),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.6, .1),
      toes: 180,
      left: Side(hand: Vector3(-.08, .58, -.24), elbow: Vector3(-1, 0, -.6)),
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 45,
    mat: (-.75, 1.05),
    gear: (stage, body) => stage
      ..cable(.8, 1.95, [body.rightHand])
      ..rod(
        body.rightHand - Vector3(0, 0, .06),
        body.rightHand + Vector3(0, 0, .06),
        radius: .016,
      ),
  ),
  'Sled_Row': Motion(
    start: Pose(
      hip: Vector2(-.14, .84),
      lean: 15,
      hand: Vector3(.46, 1.02, .16),
      elbow: Vector3(-1, -.2, .3),
      ankle: Vector3(.02, .09, .15),
    ),
    end: Pose(
      hip: Vector2(-.18, .84),
      lean: 4,
      hand: Vector3(.03, .98, .24),
      elbow: Vector3(-1, -.2, .3),
      ankle: Vector3(.02, .09, .15),
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 40,
    mat: (-.5, 1.95),
    matWidth: 0.8,
    gear: (stage, body) {
      stage.sled(1.5);
      for (final arm in body.arms) {
        stage.rod(
          Vector3(1.15, .12, .1 * arm.tip.z.sign),
          arm.tip,
          radius: .008,
        );
      }
    },
  ),
  'Leverage_High_Row': Motion(
    start: Pose(
      hip: Vector2(-.05, .53),
      lean: 8,
      hand: Vector3(.34, 1.4, .26),
      elbow: Vector3(-.3, -1, .4),
      ankle: Vector3(.32, .09, .16),
    ),
    end: Pose(
      hip: Vector2(-.05, .53),
      lean: -2,
      hand: Vector3(.08, 1, .3),
      elbow: Vector3(-.3, -1, .4),
      ankle: Vector3(.32, .09, .16),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 125,
    mat: (-.4, .95),
    matWidth: 1,
    gear: (stage, body) {
      stage
        ..seat()
        ..tower(.75, 1.7)
        ..box(
          Vector3(.2, .82, 0),
          Vector3(.07, .3, .24),
          Tone.pad,
          depth: stage.depthOf(body.front) < 0
              ? null
              : stage.depthOf(body.at(.2, 0, 0)) + .12,
          behind: true,
        );
      for (final arm in body.arms) {
        final z = .36 * arm.tip.z.sign;
        stage
          ..rod(
            Vector3(.75, 1.6, z),
            Vector3(arm.tip.x, arm.tip.y, z),
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(arm.tip, Vector3(arm.tip.x, arm.tip.y, z))
          ..disc(Vector3(.75, 1.6, z + .09 * arm.tip.z.sign), .17, .05);
      }
      stage.rod(
        Vector3(.75, 1.6, -.4),
        Vector3(.75, 1.6, .4),
        radius: .025,
        tone: Tone.frame,
      );
    },
  ),
  'Cable_Incline_Pushdown': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.45, 1.32, .16),
      elbow: Vector3(0, .2, 1),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(.12, .75, .16),
      elbow: Vector3(0, .2, 1),
      ankle: Vector3(.42, .09, .2),
    ),
    handVia: Vector3(-.06, 1.22, .16),
    out: 'Push down',
    back: 'Let up',
    liftsFirst: true,
    yaw: -35,
    mat: (-1.3, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..cable(-1.05, 1.9, [body.hands])
        ..handle(body.hands, .25);
    },
  ),
  'Upright_Cable_Row': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.13, .92, .12),
      elbow: Vector3(-.2, .3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.33, .12),
      elbow: Vector3(-.1, .7, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.35, .8),
    gear: (stage, body) => stage
      ..cable(.5, .12, [body.hands], tall: 1.6)
      ..handle(body.hands, .22),
  ),
  'Upright_Row_-_With_Bands': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.13, .92, .12),
      elbow: Vector3(-.2, .3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.33, .12),
      elbow: Vector3(-.1, .7, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage.band(Vector3(.05, .02, .12 * arm.tip.z.sign), arm.tip);
      }
    },
  ),
  'Standing_Dumbbell_Upright_Row': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, .92, .16),
      elbow: Vector3(-.2, .3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.33, .17),
      elbow: Vector3(-.1, .7, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'Smith_Machine_Upright_Row': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, .92, .17),
      elbow: Vector3(-.2, .3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.33, .17),
      elbow: Vector3(-.1, .7, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.4, .55),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(.14)
        ..barbell(body.rightHand);
    },
  ),
  'Smith_Machine_Bent_Over_Row': Motion(
    start: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.2, .55, .25),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.18, .85),
      lean: 60,
      hand: Vector3(.2, .8, .25),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, .6),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(.2)
        ..barbell(body.rightHand);
    },
  ),
  'Kettlebell_Sumo_High_Pull': Motion(
    start: Pose(
      hip: Vector2(-.25, .55),
      lean: 48,
      hand: Vector3(.06, .36, .05),
      elbow: Vector3(-.2, .3, 1),
      ankle: Vector3(0, .09, .3),
      knee: Vector3(.8, 0, 1),
    ),
    steps: [
      Pose(
        hip: Vector2(-.05, .86),
        lean: 10,
        hand: Vector3(.14, .86, .05),
        elbow: Vector3(-.2, .3, 1),
        ankle: Vector3(0, .09, .3),
        knee: Vector3(.8, 0, 1),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .91),
      lean: 0,
      hand: Vector3(.17, 1.3, .06),
      elbow: Vector3(0, .8, 1),
      ankle: Vector3(0, .09, .3),
      knee: Vector3(.8, 0, 1),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.55, .5),
    matWidth: 0.9,
    gear: (stage, body) => stage.kettlebell(body.hands),
  ),
  'V-Bar_Pullup': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(.02, 2.1, .06),
      elbow: Vector3(.8, -1, .3),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(-.2, 1.42),
      lean: -18,
      hand: Vector3(.02, 2.1, .06),
      elbow: Vector3(.8, -1, .3),
      ankle: Vector3(-.45, .8, .1),
      toes: -60,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) => stage
      ..pullUpBar()
      ..rod(Vector3(-.12, 2.13, -.05), Vector3(.12, 2.13, -.05), radius: .016)
      ..rod(Vector3(-.12, 2.13, .05), Vector3(.12, 2.13, .05), radius: .016),
  ),
  'Mixed_Grip_Chin': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.15, .22),
      elbow: Vector3(.6, -1, .1),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
      left: Side(hand: Vector3(0, 2.15, -.28), elbow: Vector3(0, -1, -.4)),
    ),
    end: Pose(
      hip: Vector2(-.05, 1.46),
      lean: -12,
      hand: Vector3(0, 2.15, .22),
      elbow: Vector3(.6, -1, .1),
      ankle: Vector3(-.35, .84, .1),
      toes: -60,
      left: Side(hand: Vector3(0, 2.15, -.28), elbow: Vector3(0, -1, -.4)),
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Wide-Grip_Rear_Pull-Up': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.13, .46),
      elbow: Vector3(0, -1, .5),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
      nod: 15,
    ),
    end: Pose(
      hip: Vector2(-.08, 1.38),
      lean: 8,
      hand: Vector3(0, 2.13, .46),
      elbow: Vector3(0, -1, .5),
      ankle: Vector3(-.36, .76, .1),
      toes: -60,
      nod: 22,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Weighted_Pull_Ups': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(-.05, 1.46),
      lean: -12,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(-.34, .84, .1),
      toes: -60,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) {
      final belt = body.hip + Vector3(.12, -.02, 0);
      final low = belt - Vector3(0, .42, 0);
      stage
        ..pullUpBar()
        ..rod(belt, low, radius: .008)
        ..disc(low, .15, .05, axis: Vector3(1, 0, 0));
    },
  ),
  'Band_Assisted_Pull-Up': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(-.12, .62, .1),
      knee: Vector3(1, 0, .1),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(-.05, 1.46),
      lean: -8,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(-.17, .96, .1),
      knee: Vector3(1, 0, .1),
      toes: -60,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) {
      stage.pullUpBar();
      for (final leg in body.legs) {
        stage.band(
          Vector3(0, 2.13, .04 * leg.root.z.sign),
          leg.joint - Vector3(.05, .05, 0),
        );
      }
    },
  ),
  'Scapular_Pull-Up': Motion(
    start: Pose(
      hip: Vector2(0, 1.07),
      lean: 0,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
      shrug: 0.07,
    ),
    end: Pose(
      hip: Vector2(-.03, 1.18),
      lean: -6,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(-.33, .56, .1),
      toes: -60,
      shrug: -0.02,
    ),
    out: 'Pull the shoulders down',
    back: 'Relax',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'One_Arm_Chin-Up': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.15, .04),
      elbow: Vector3(.6, -1, .1),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
      aside: -0.14,
      left: Side(hand: Vector3(.12, 1.3, -.2), elbow: Vector3(-.3, -.6, -1)),
    ),
    end: Pose(
      hip: Vector2(-.05, 1.44),
      lean: -10,
      hand: Vector3(0, 2.15, .04),
      elbow: Vector3(.6, -1, .1),
      ankle: Vector3(-.35, .82, .1),
      toes: -60,
      aside: -0.12,
      left: Side(hand: Vector3(.1, 1.6, -.2), elbow: Vector3(-.3, -.6, -1)),
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Side_To_Side_Chins': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.13, .42),
      elbow: Vector3(0, -1, .5),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
      aside: 0,
    ),
    end: Pose(
      hip: Vector2(-.06, 1.42),
      lean: -10,
      hand: Vector3(0, 2.13, .42),
      elbow: Vector3(0, -1, .5),
      ankle: Vector3(-.36, .8, .1),
      toes: -60,
      aside: 0.2,
    ),
    out: 'Pull up to one side',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Gironda_Sternum_Chins': Motion(
    start: Pose(
      hip: Vector2(.16, 1.14),
      lean: -20,
      hand: Vector3(0, 2.15, .2),
      elbow: Vector3(.4, -1, .3),
      ankle: Vector3(-.05, .5, .1),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(.28, 1.53),
      lean: -62,
      hand: Vector3(0, 2.15, .2),
      elbow: Vector3(.4, -1, .3),
      ankle: Vector3(.3, .78, .1),
      toes: -60,
      nod: -20,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 130,
    mat: (-.4, .5),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Muscle_Up': Motion(
    start: Pose(
      hip: Vector2(0, 1.12),
      lean: 0,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(-.3, -1, .4),
      ankle: Vector3(-.3, .5, .1),
      toes: -60,
    ),
    steps: [
      Pose(
        hip: Vector2(-.15, 1.38),
        lean: -6,
        hand: Vector3(0, 2.15, .3),
        elbow: Vector3(-.4, -1, .5),
        ankle: Vector3(-.42, .78, .1),
        toes: -60,
      ),
      Pose(
        hip: Vector2(-.5, 1.72),
        lean: 30,
        hand: Vector3(0, 2.15, .3),
        elbow: Vector3(-.5, -.6, .8),
        ankle: Vector3(-.65, 1.05, .1),
        toes: -60,
      ),
      Pose(
        hip: Vector2(-.3, 1.98),
        lean: 25,
        hand: Vector3(0, 2.15, .3),
        elbow: Vector3(-1, 0, .6),
        ankle: Vector3(-.48, 1.3, .1),
        toes: -60,
      ),
    ],
    end: Pose(
      hip: Vector2(-.1, 2.12),
      lean: 8,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(-1, .1, .4),
      ankle: Vector3(-.3, 1.44, .1),
      toes: -60,
    ),
    out: 'Pull up and over',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.4, .4),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Kipping_Muscle_Up': Motion(
    start: Pose(
      hip: Vector2(-.12, 1.13),
      lean: -14,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(-.3, -1, .4),
      ankle: Vector3(-.45, .45, .1),
      toes: -60,
    ),
    steps: [
      Pose(
        hip: Vector2(-.05, 1.2),
        lean: -20,
        hand: Vector3(0, 2.15, .3),
        elbow: Vector3(-.3, -1, .4),
        ankle: Vector3(.42, .8, .1),
        toes: -60,
      ),
      Pose(
        hip: Vector2(-.25, 1.45),
        lean: -3,
        hand: Vector3(0, 2.15, .3),
        elbow: Vector3(-.2, -.5, 1.1),
        ankle: Vector3(-.12, .92, .1),
        toes: -60,
      ),
      Pose(
        hip: Vector2(-.5, 1.72),
        lean: 30,
        hand: Vector3(0, 2.15, .3),
        elbow: Vector3(-.5, -.6, .8),
        ankle: Vector3(-.65, 1.05, .1),
        toes: -60,
      ),
      Pose(
        hip: Vector2(-.3, 1.98),
        lean: 25,
        hand: Vector3(0, 2.15, .3),
        elbow: Vector3(-1, 0, .6),
        ankle: Vector3(-.48, 1.3, .1),
        toes: -60,
      ),
    ],
    end: Pose(
      hip: Vector2(-.1, 2.12),
      lean: 8,
      hand: Vector3(0, 2.15, .3),
      elbow: Vector3(-1, .1, .4),
      ankle: Vector3(-.3, 1.44, .1),
      toes: -60,
    ),
    out: 'Swing up and over',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, .6),
    gear: (stage, body) => stage.pullUpBar(),
  ),
  'Rope_Climb': Motion(
    start: Pose(
      hip: Vector2(-.1, .98),
      lean: 0,
      hand: Vector3(0, 1.96, .03),
      elbow: Vector3(.3, -1, .6),
      ankle: Vector3(.04, .42, .06),
      knee: Vector3(1, .3, .3),
      toes: -20,
      left: Side(hand: Vector3(0, 1.7, -.03), elbow: Vector3(.3, -1, -.6)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.1, 1.16),
        lean: 0,
        hand: Vector3(0, 1.96, .03),
        elbow: Vector3(.3, -1, .6),
        ankle: Vector3(.04, .74, .06),
        knee: Vector3(1, .3, .3),
        toes: -20,
        left: Side(hand: Vector3(0, 2.26, -.03), elbow: Vector3(.3, -1, -.6)),
      ),
    ],
    end: Pose(
      hip: Vector2(-.1, 1.36),
      lean: 0,
      hand: Vector3(0, 2.1, .03),
      elbow: Vector3(.3, -1, .6),
      ankle: Vector3(.04, .78, .06),
      knee: Vector3(1, .3, .3),
      toes: -20,
      left: Side(hand: Vector3(0, 2.3, -.03), elbow: Vector3(.3, -1, -.6)),
    ),
    out: 'Climb',
    back: 'Slide back down',
    yaw: 130,
    mat: (-.45, .45),
    gear: (stage, body) => stage.toned(
      [(Vector3(0, 2.7, 0), .02), (Vector3(0, .05, 0), .02)],
      Tone.frame,
      depth: stage.depthOf(Vector3(.02, 1.3, 0)),
    ),
  ),
  'London_Bridges': Motion(
    start: Pose(
      hip: Vector2(-.04, 1.2),
      lean: 0,
      hand: Vector3(.18, 1.5, .03),
      elbow: Vector3(.2, -1, .6),
      ankle: Vector3(0, .36, .08),
      left: Side(hand: Vector3(.18, 1.75, -.03), elbow: Vector3(.2, -1, -.6)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.42, 1.07),
        lean: -30,
        hand: Vector3(-.2, 1.42, .03),
        elbow: Vector3(.2, -1, .6),
        ankle: Vector3(0, .36, .08),
        left: Side(
          hand: Vector3(-.25, 1.26, -.03),
          elbow: Vector3(.2, -1, -.6),
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(-.7, .85),
      lean: -58,
      hand: Vector3(-.62, 1.2, .03),
      elbow: Vector3(.2, -1, .6),
      ankle: Vector3(0, .36, .08),
      left: Side(hand: Vector3(-.5, 1.38, -.03), elbow: Vector3(.2, -1, -.6)),
    ),
    out: 'Lean back, hand over hand',
    back: 'Pull yourself up',
    yaw: -30,
    mat: (-1.4, .5),
    gear: (stage, body) {
      final hand = body.hands;
      stage
        ..block(.02, .27, width: .8)
        ..rod(Vector3(.2, 2.6, 0), hand, radius: .016, tone: Tone.frame)
        ..rod(hand, Vector3(hand.x, .1, 0), radius: .016, tone: Tone.frame);
    },
  ),
  'Inverted_Row_with_Straps': Motion(
    start: Pose(
      hip: Vector2(.367, .305),
      lean: -75.5,
      hand: Vector3(0, .95, .24),
      elbow: Vector3(.3, -1, .6),
      ankle: Vector3(1.2, .09, .1),
      knee: Vector3(0, 1, .1),
      toes: 75,
    ),
    end: Pose(
      hip: Vector2(.475, .552),
      lean: -57.5,
      hand: Vector3(.05, .95, .24),
      elbow: Vector3(.3, -1, .6),
      ankle: Vector3(1.2, .09, .1),
      knee: Vector3(0, 1, .1),
      toes: 75,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.45, 1.4),
    matWidth: 0.9,
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage
          ..rod(
            Vector3(0, 2.1, .16 * arm.tip.z.sign),
            arm.tip,
            radius: .009,
            tone: Tone.pad,
          )
          ..rod(
            arm.tip - Vector3(0, 0, .06),
            arm.tip + Vector3(0, 0, .06),
            radius: .016,
          );
      }
      stage.rod(
        Vector3(0, 2.1, -.5),
        Vector3(0, 2.1, .5),
        radius: .025,
        tone: Tone.frame,
      );
    },
  ),
  'Suspended_Row': Motion(
    start: Pose(
      hip: Vector2(.3, .62),
      lean: -52,
      hand: Vector3(.12, 1.4, .18),
      elbow: Vector3(0, -1, .6),
      ankle: Vector3(.92, .09, .1),
      knee: Vector3(0, 1, .1),
      toes: 30,
    ),
    end: Pose(
      hip: Vector2(.48, .81),
      lean: -35,
      hand: Vector3(.34, 1.18, .24),
      elbow: Vector3(0, -1, .6),
      ankle: Vector3(.92, .09, .1),
      knee: Vector3(0, 1, .1),
      toes: 30,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.35, 1.2),
    matWidth: 0.9,
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage
          ..rod(
            Vector3(.25, 2.1, .16 * arm.tip.z.sign),
            arm.tip,
            radius: .009,
            tone: Tone.pad,
          )
          ..rod(
            arm.tip - Vector3(0, 0, .06),
            arm.tip + Vector3(0, 0, .06),
            radius: .016,
          );
      }
      stage.rod(
        Vector3(.25, 2.1, -.5),
        Vector3(.25, 2.1, .5),
        radius: .025,
        tone: Tone.frame,
      );
    },
  ),
  'Bodyweight_Mid_Row': Motion(
    start: Pose(
      hip: Vector2(.28, 1.42),
      lean: -88,
      hand: Vector3(0, 2.05, .28),
      elbow: Vector3(0, -1, .6),
      ankle: Vector3(.22, 2.02, .1),
      knee: Vector3(-1, .3, .3),
      toes: 20,
    ),
    end: Pose(
      hip: Vector2(.28, 1.7),
      lean: -80,
      hand: Vector3(0, 2.05, .28),
      elbow: Vector3(0, -1, .6),
      ankle: Vector3(.24, 2.24, .1),
      knee: Vector3(-1, .3, .3),
      toes: 20,
    ),
    out: 'Pull up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.5, .5),
    gear: (stage, body) {
      stage.rod(Vector3(0, 2.05, -.62), Vector3(0, 2.05, .62), radius: .018);
      for (final side in [1.0, -1.0]) {
        stage
          ..box(
            Vector3(0, 1.03, .64 * side),
            Vector3(.07, 2.06, .06),
            Tone.frame,
            behind: false,
          )
          ..box(Vector3(0, .03, .64 * side), Vector3(.7, .06, .08), Tone.frame);
      }
    },
  ),
  'Incline_Bench_Pull': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.22, .42, .26),
      elbow: Vector3(-.3, .5, 1),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.16, .72, .44),
      elbow: Vector3(-.3, .5, 1),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-.85, .6),
    gear: (stage, body) {
      stage
        ..chestPad(body)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Middle_Back_Shrug': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.2, .4, .24),
      elbow: Vector3(-1, .3, .6),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
      shrug: 0.02,
    ),
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.12, .5, .28),
      elbow: Vector3(-1, .3, .6),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
      shrug: -0.05,
    ),
    out: 'Squeeze the shoulder blades',
    back: 'Relax',
    liftsFirst: true,
    yaw: 40,
    mat: (-.85, .6),
    gear: (stage, body) {
      stage
        ..chestPad(body)
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Lying_Cambered_Barbell_Row': Motion(
    start: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.02, .42, .34),
      elbow: Vector3(-.4, .5, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.02, .72, .36),
      elbow: Vector3(-.4, .5, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-1.4, .5),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..box(Vector3(-.35, .41, 0), Vector3(.1, .82, .24), Tone.frame)
        ..box(Vector3(-1.05, .41, 0), Vector3(.1, .82, .24), Tone.frame)
        ..box(Vector3(-.5, .78, 0), Vector3(1.4, .07, .28), Tone.pad)
        ..barbell(body.rightHand, plate: .16);
    },
  ),
  'Bent-Arm_Barbell_Pullover': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.02, 1.02, .22),
      elbow: Vector3(.5, .2, .8),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.42, .62, .22),
      elbow: Vector3(.5, .2, .8),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.3, .92, .22),
    out: 'Lower',
    back: 'Pull over',
    yaw: 35,
    mat: (-.75, .98),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..flatBench()
        ..barbell(body.rightHand, half: .7, plate: .14);
    },
  ),
  'Hyperextensions_With_No_Hyperextension_Bench': Motion(
    start: Pose(
      hip: Vector2(.56, .55),
      lean: 150,
      hand: Vector3(.12, .13, -.07),
      elbow: Vector3(1, .3, .5),
      ankle: Vector3(-.29, .55, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(.56, .55),
      lean: 84,
      hand: Vector3(.12, .13, -.07),
      elbow: Vector3(1, .3, .5),
      ankle: Vector3(-.29, .55, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      handsHeld: true,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.5, 1.2),
    gear: (stage, body) => stage
      ..flatBench()
      ..rod(
        Vector3(-.24, .68, -.2),
        Vector3(-.24, .68, .2),
        radius: .035,
        tone: Tone.pad,
      ),
  ),
  'Weighted_Ball_Hyperextension': Motion(
    start: Pose(
      hip: Vector2(-.06, .52),
      lean: 112,
      hand: Vector3(.02, .2, .1),
      elbow: Vector3(.6, .3, .8),
      ankle: Vector3(-.78, .16, .16),
      knee: Vector3(0, -1, .1),
      toes: -60,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.06, .52),
      lean: 62,
      hand: Vector3(.02, .2, .1),
      elbow: Vector3(.6, .3, .8),
      ankle: Vector3(-.78, .16, .16),
      knee: Vector3(0, -1, .1),
      toes: -60,
      handsHeld: true,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-1, .8),
    gear: (stage, body) => stage
      ..ball(Vector3(.12, .28, 0), .28, Tone.frame)
      ..disc(body.at(-.02, .2, 0), .13, .035, axis: body.chestFront),
  ),
  'Seated_Good_Mornings': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.34, .09, .24),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 58,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(.34, .09, .24),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Rise',
    yaw: -40,
    mat: (-.45, .7),
    matWidth: 0.8,
    gear: (stage, body) => stage
      ..seat()
      ..barbell(body.at(0, -.1, 0)),
  ),
  'Stiff_Leg_Barbell_Good_Morning': Motion(
    start: Pose(
      hip: Vector2(0, .95),
      lean: 3,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.13, .94),
      lean: 80,
      hand: Vector3(-.03, -.1, .36),
      elbow: Vector3(.6, -.5, .2),
      ankle: Vector3(0, .09, .12),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: 50,
    mat: (-.45, .65),
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Straight_Bar_Bench_Mid_Rows': Motion(
    start: Pose(
      hip: Vector2(-.24, 1.22),
      lean: 62,
      hand: Vector3(.22, .94, .28),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(-.05, .54, .12),
    ),
    end: Pose(
      hip: Vector2(-.24, 1.22),
      lean: 62,
      hand: Vector3(0, 1.17, .28),
      elbow: Vector3(-1, .5, .3),
      ankle: Vector3(-.05, .54, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.75, .75),
    gear: (stage, body) {
      stage
        ..box(Vector3(-.45, .2, 0), Vector3(.1, .4, .24), Tone.frame)
        ..box(Vector3(.3, .2, 0), Vector3(.1, .4, .24), Tone.frame)
        ..box(Vector3(-.05, .42, 0), Vector3(1.1, .07, .34), Tone.pad)
        ..barbell(body.rightHand);
    },
  ),
  'Catch_and_Overhead_Throw': Motion(
    start: Pose(
      hip: Vector2(.05, .9),
      lean: -18,
      hand: Vector3(-.22, 1.72, .11),
      elbow: Vector3(.8, .5, .6),
      ankle: Vector3(0, .09, .14),
    ),
    steps: [
      Pose(
        hip: Vector2(.03, .91),
        lean: 2,
        hand: Vector3(.18, 1.92, .11),
        elbow: Vector3(.8, .5, .6),
        ankle: Vector3(0, .09, .14),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .9),
      lean: 18,
      hand: Vector3(.68, 1.5, .11),
      elbow: Vector3(.8, .5, .6),
      ankle: Vector3(0, .09, .14),
    ),
    out: 'Throw',
    back: 'Catch',
    liftsFirst: true,
    yaw: -35,
    mat: (-.6, 1.6),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(
            .06 + (body.reach > .75 ? (body.reach - .75) * 5 : 0.0),
            0,
            0,
          ),
      .13,
    ),
  ),
  'Overhead_Slam': Motion(
    start: Pose(
      hip: Vector2(0, .97),
      lean: -5,
      hand: Vector3(.06, 1.94, .11),
      elbow: Vector3(.8, .3, .8),
      ankle: Vector3(0, .11, .16),
      toes: -15,
    ),
    steps: [
      Pose(
        hip: Vector2(-.1, .86),
        lean: 22,
        hand: Vector3(.5, 1.36, .11),
        elbow: Vector3(.8, .3, .8),
        ankle: Vector3(0, .09, .16),
        toes: 0,
      ),
    ],
    end: Pose(
      hip: Vector2(-.26, .62),
      lean: 58,
      hand: Vector3(.42, .55, .11),
      elbow: Vector3(.8, .3, .8),
      ankle: Vector3(0, .09, .16),
      toes: 0,
    ),
    out: 'Slam it down',
    back: 'Catch and rise',
    liftsFirst: true,
    yaw: -35,
    mat: (-.55, .9),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(.05, -(body.reach > .8 ? (body.reach - .8) * 1.4 : 0.0), 0),
      .13,
    ),
  ),
};
