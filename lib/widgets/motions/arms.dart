import 'package:vector_math/vector_math_64.dart';

import '../lifter_body.dart';
import '../lifter_motion.dart';
import '../lifter_stage.dart';
import 'gear.dart';

final armsMotions = {
  'Triceps_Pushdown': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.34, 1.23, .1),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.13, .87, .15),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.02, .13),
    out: 'Push down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 160,
    mat: (-.3, .75),
    gear: (stage, body) {
      final hand = Vector3(body.rightHand.x, body.rightHand.y, 0);
      stage
        ..cable(.5, 2.02, [hand])
        ..rod(
          hand - Vector3(0, 0, .22),
          hand + Vector3(0, 0, .22),
          radius: .014,
        );
    },
  ),
  'Dumbbell_Bicep_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .23),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .21),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, .22),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -15,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'Barbell_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .22),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .22),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, .22),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand, half: .75, plate: .14),
  ),
  'EZ-Bar_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .15),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .15),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, .15),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand, half: .5, plate: .12),
  ),
  'Hammer_Curls': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .23),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .21),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, .22),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    gear: (stage, body) => stage.dumbbells(body),
  ),
  'Incline_Dumbbell_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -40,
      hand: Vector3(-.28, .4, .26),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -40,
      hand: Vector3(-.13, .87, .25),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .15),
    ),
    handVia: Vector3(-.02, .66, .26),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.55, .65),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Preacher_Curl': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.42, .64, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.26, 1.08, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    handVia: Vector3(.49, .9, .17),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.4, .7),
    gear: (stage, body) {
      stage
        ..seat(x: -.1)
        ..box(Vector3(.4, .28, 0), Vector3(.09, .56, .12), Tone.frame)
        ..box(
          Vector3(.25, .69, 0),
          Vector3(.4, .07, .5),
          Tone.pad,
          angle: -45,
          behind: false,
        )
        ..barbell(body.rightHand, half: .5, plate: .12);
    },
  ),
  'Standing_Biceps_Cable_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .22),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .2),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, .22),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.35, 1),
    gear: (stage, body) {
      final hand = Vector3(body.rightHand.x, body.rightHand.y, 0);
      stage
        ..cable(.7, .15, [hand], tall: 1.6)
        ..rod(hand - Vector3(0, 0, .3), hand + Vector3(0, 0, .3), radius: .014);
    },
  ),
  'Triceps_Pushdown_-_Rope_Attachment': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.34, 1.23, .07),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.13, .88, .2),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.03, .1),
    out: 'Push down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 160,
    mat: (-.3, .75),
    gear: (stage, body) {
      final hand = body.rightHand;
      final knot = Vector3(hand.x + .03, hand.y + .17, 0);
      stage.cable(.5, 2.02, [knot]);
      for (final arm in body.arms) {
        stage.rod(knot, arm.tip, tone: Tone.pad);
      }
    },
  ),
  'Triceps_Overhead_Extension_with_Rope': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 10,
      hand: Vector3(-.08, 1.6, .08),
      elbow: Vector3(1, 1, .1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 10,
      hand: Vector3(.3, 1.92, .12),
      elbow: Vector3(1, 1, .1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(0, 1.9, .1),
    out: 'Extend',
    back: 'Let back',
    liftsFirst: true,
    yaw: -25,
    mat: (-1.05, .4),
    gear: (stage, body) {
      final hand = body.rightHand;
      final knot = Vector3(hand.x - .15, hand.y - .08, 0);
      stage.cable(-.8, 1.3, [knot]);
      for (final arm in body.arms) {
        stage.rod(knot, arm.tip, tone: Tone.pad);
      }
    },
  ),
  'EZ-Bar_Skullcrusher': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .14),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.24, .93, .14),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.15, 1.08, .14),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..barbell(body.rightHand, half: .5, plate: .12);
    },
  ),
  'Close-Grip_Barbell_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.11, .17),
      elbow: Vector3(.6, -.8, .25),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.15, .75, .17),
      elbow: Vector3(.6, -.8, .25),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..barbell(body.rightHand);
    },
  ),
  'Dips_-_Triceps_Version': Motion(
    start: Pose(
      hip: Vector2(-.03, 1.07),
      lean: 3,
      hand: Vector3(0, 1.07, .3),
      elbow: Vector3(-1, .2, .3),
      ankle: Vector3(-.3, .45, .1),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(-.05, .81),
      lean: 8,
      hand: Vector3(0, 1.07, .3),
      elbow: Vector3(-1, .2, .3),
      ankle: Vector3(-.33, .19, .1),
      toes: -60,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: 35,
    mat: (-.6, .5),
    gear: (stage, body) => stage.dipBars(),
  ),
  'Bench_Dips': Motion(
    start: Pose(
      hip: Vector2(.06, .48),
      lean: 2,
      hand: Vector3(-.12, .45, .26),
      elbow: Vector3(-1, .3, .1),
      ankle: Vector3(.85, .09, .1),
      knee: Vector3(0, 1, .1),
      toes: 40,
    ),
    end: Pose(
      hip: Vector2(.1, .25),
      lean: 6,
      hand: Vector3(-.12, .45, .26),
      elbow: Vector3(-1, .3, .1),
      ankle: Vector3(.85, .09, .1),
      knee: Vector3(0, 1, .1),
      toes: 40,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-.55, 1.1),
    matWidth: 1.1,
    gear: (stage, body) => stage.crossBench(-.24, .42),
  ),
  'Tricep_Dumbbell_Kickback': Motion(
    start: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(0, .7, .22),
      elbow: Vector3(-1, 1, .1),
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
      hand: Vector3(-.28, .92, .22),
      elbow: Vector3(-1, 1, .1),
      ankle: Vector3(-.15, .09, .16),
      left: Side(
        hand: Vector3(.3, .43, -.2),
        elbow: Vector3(-1, 0, -.2),
        ankle: Vector3(-.56, .47, -.12),
        knee: Vector3(.5, -1, 0),
        toes: 180,
      ),
    ),
    handVia: Vector3(-.18, .76, .22),
    out: 'Extend',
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
        ..dumbbells(body, null, false);
    },
  ),
  'Standing_Dumbbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .05),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.25, 1.55, .05),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(-.18, 1.8, .05),
    out: 'Lower',
    back: 'Extend',
    yaw: -30,
    gear: (stage, body) {
      final arm = body.arms.first;
      final along = (arm.tip - arm.joint)
        ..z = 0
        ..normalize();
      stage.dumbbell(body.hands + along * .05, along);
    },
  ),
  'Seated_Triceps_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(0, 1.52, .05),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(-.25, 1.14, .05),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(.42, .09, .15),
    ),
    handVia: Vector3(-.18, 1.39, .05),
    out: 'Lower',
    back: 'Extend',
    yaw: -30,
    mat: (-.45, .7),
    gear: (stage, body) {
      final arm = body.arms.first;
      final along = (arm.tip - arm.joint)
        ..z = 0
        ..normalize();
      stage
        ..seat()
        ..dumbbell(body.hands + along * .05, along);
    },
  ),
  'Lying_Dumbbell_Tricep_Extension': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.1, .2),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.24, .9, .2),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.15, 1.06, .2),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body);
    },
  ),
  'Concentration_Curls': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 38,
      hand: Vector3(.36, .4, .1),
      elbow: Vector3(-.4, -1, 0),
      ankle: Vector3(.34, .09, .3),
      knee: Vector3(1, .6, .8),
      left: Side(hand: Vector3(.36, .56, -.3), elbow: Vector3(-.5, 0, -1)),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 38,
      hand: Vector3(.4, .86, .06),
      elbow: Vector3(-.4, -1, 0),
      ankle: Vector3(.34, .09, .3),
      knee: Vector3(1, .6, .8),
      left: Side(hand: Vector3(.36, .56, -.3), elbow: Vector3(-.5, 0, -1)),
    ),
    handVia: Vector3(.56, .62, .08),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.45, .7),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..seat()
        ..dumbbells(body, Vector3(0, 0, 1), false);
    },
  ),
  'Seated_Dumbbell_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(.04, .48, .28),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(.2, .93, .25),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .12),
    ),
    handVia: Vector3(.29, .71, .27),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -45,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Cable_Hammer_Curls_-_Rope_Attachment': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.1, .91, .1),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.22, 1.33, .13),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.3, 1.12, .11),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.35, 1),
    gear: (stage, body) {
      final knot = body.hands + Vector3(.09, -.12, 0);
      stage
        ..cable(.7, .15, [knot], tall: 1.6)
        ..rope(body, knot);
    },
  ),
  'Reverse_Barbell_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.08, .9, .19),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.22, 1.33, .19),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.3, 1.12, .19),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand, half: .75, plate: .12),
  ),
  'Spider_Curl': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.24, .38, .15),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.42, .8, .15),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    handVia: Vector3(.46, .58, .15),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-.85, .7),
    gear: (stage, body) {
      stage
        ..chestPad(body)
        ..barbell(body.rightHand, half: .5, plate: .12);
    },
  ),
  'Reverse_Grip_Triceps_Pushdown': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.34, 1.23, .13),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.13, .87, .15),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.02, .14),
    out: 'Push down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 160,
    mat: (-.3, .75),
    gear: (stage, body) => stage
      ..cable(.5, 2.02, [body.hands])
      ..handle(body.hands, .22),
  ),
  'Triceps_Pushdown_-_V-Bar_Attachment': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.34, 1.21, .08),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.15, .87, .09),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.3, 1.02, .085),
    out: 'Push down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 160,
    mat: (-.3, .75),
    gear: (stage, body) {
      final top = body.hands + Vector3(.02, .09, 0);
      stage
        ..cable(.5, 2.02, [top])
        ..rope(body, top);
    },
  ),
  'Cable_One_Arm_Tricep_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.34, 1.23, .16),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 8,
      hand: Vector3(.13, .87, .2),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    handVia: Vector3(.29, 1.02, .18),
    out: 'Push down',
    back: 'Let up',
    liftsFirst: true,
    yaw: 160,
    mat: (-.3, .75),
    gear: (stage, body) => stage
      ..cable(.5, 2.02, [body.rightHand])
      ..rod(
        body.rightHand - Vector3(0, 0, .06),
        body.rightHand + Vector3(0, 0, .06),
        radius: .018,
        tone: Tone.pad,
      ),
  ),
  'Push-Ups_-_Close_Triceps_Position': Motion(
    start: Pose(
      hip: Vector2(0, .44),
      lean: 71.4,
      hand: Vector3(.46, .05, .09),
      elbow: Vector3(-1, .3, .3),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(.04, .23),
      lean: 86.2,
      hand: Vector3(.46, .05, .09),
      elbow: Vector3(-1, .3, .3),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-.95, .9),
    gear: (stage, body) {},
  ),
  'Alternate_Hammer_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .23),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.2, 1.34, -0.21)),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 2,
        hand: Vector3(.29, 1.12, .22),
        elbow: Vector3(-1, -.1, 0),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(0.29, 1.12, -0.22)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .21),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.07, 0.9, -0.23)),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: -30,
    gear: (stage, body) => stage.dumbbells(body),
  ),
  'Dumbbell_Alternate_Bicep_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .23),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.2, 1.34, -0.21)),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 2,
        hand: Vector3(.29, 1.12, .22),
        elbow: Vector3(-1, -.1, 0),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(0.29, 1.12, -0.22)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .21),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.07, 0.9, -0.23)),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: -15,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'Cross_Body_Hammer_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .23),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.22, 1.3, 0.02)),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 2,
        hand: Vector3(.29, 1.12, .22),
        elbow: Vector3(-1, -.1, 0),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(0.29, 1.12, -0.22)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.22, 1.3, -.02),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.07, 0.9, -0.23)),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: -25,
    gear: (stage, body) => stage.dumbbells(body),
  ),
  'Close-Grip_EZ_Bar_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .1),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .1),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, 0.1),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand, half: .5, plate: .12),
  ),
  'Close-Grip_Standing_Barbell_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .1),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .1),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, 0.1),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand, half: .75, plate: .14),
  ),
  'Wide-Grip_Standing_Barbell_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .38),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .38),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, 0.38),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand, half: .8, plate: .14),
  ),
  'Close-Grip_EZ-Bar_Curl_with_Band': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .1),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .1),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, 0.1),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.band(
          Vector3(.03, .02, .12 * side),
          Vector3(body.hands.x, body.hands.y, .2 * side),
        );
      }
      stage.barbell(body.rightHand, half: .5, plate: .12);
    },
  ),
  'Standing_Inner-Biceps_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .33),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .44),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, 0.385),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -25,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'Drag_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.13, .9, .22),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -3,
      hand: Vector3(.15, 1.24, .22),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand, half: .75, plate: .14),
  ),
  'Reverse_Plate_Curls': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .14),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .14),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, 0.14),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    gear: (stage, body) {
      final arm = body.arms.first;
      final along = (arm.tip - arm.joint)
        ..z = 0
        ..normalize();
      stage.disc(
        body.hands + along * .1,
        .16,
        .04,
        axis: Vector3(-along.y, along.x, 0),
      );
    },
  ),
  'Zottman_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .23),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .21),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.29, 1.12, .22),
    out: 'Curl, then turn the palms',
    back: 'Lower',
    liftsFirst: true,
    yaw: -15,
    gear: (stage, body) {
      final turn = 3.14 * ((body.reach - .75) / .25).clamp(0.0, 1.0);
      stage.dumbbells(
        body,
        Vector3(turn < 1.57 ? turn : 3.14 - turn, 0, 1.57 - turn)..normalize(),
      );
    },
  ),
  'Standing_One-Arm_Cable_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.07, .9, .23),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 2,
      hand: Vector3(.2, 1.34, .21),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    handVia: Vector3(.29, 1.12, .22),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.35, 1),
    gear: (stage, body) => stage
      ..cable(.7, .15, [body.rightHand], tall: 1.6)
      ..rod(
        body.rightHand - Vector3(0, 0, .06),
        body.rightHand + Vector3(0, 0, .06),
        radius: .016,
      ),
  ),
  'Overhead_Cable_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.42, .73),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.06, 1.64, .33),
      elbow: Vector3(0, -1, .4),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.03, 1.63, .6),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -65,
    matWidth: 2.3,
    gear: (stage, body) => stage.towers(body, 1.85),
  ),
  'Standing_Concentration_Curl': Motion(
    start: Pose(
      hip: Vector2(-.2, .86),
      lean: 65,
      hand: Vector3(.28, .54, .14),
      elbow: Vector3(-.6, 0, 1),
      ankle: Vector3(0, .09, .16),
      left: Side(hand: Vector3(.12, .56, -.18), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(-.2, .86),
      lean: 65,
      hand: Vector3(.34, .94, .1),
      elbow: Vector3(-.6, 0, 1),
      ankle: Vector3(0, .09, .16),
      left: Side(hand: Vector3(.12, .56, -.18), elbow: Vector3(-1, 0, -.6)),
    ),
    handVia: Vector3(.5, .72, .1),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.45, .65),
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1), false),
  ),
  'Incline_Hammer_Curls': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.28, .4, .26),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.13, .87, .25),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .2),
    ),
    handVia: Vector3(-.02, .66, .26),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.55, .65),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..dumbbells(body);
    },
  ),
  'Alternate_Incline_Dumbbell_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.28, .4, .26),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .2),
      left: Side(hand: Vector3(-0.13, 0.87, -0.25)),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .53),
        lean: -50,
        hand: Vector3(-.02, .66, .26),
        elbow: Vector3(-1, -.1, 0),
        ankle: Vector3(.42, .09, .2),
        left: Side(hand: Vector3(-0.02, 0.66, -0.26)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.13, .87, .25),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .2),
      left: Side(hand: Vector3(-0.28, 0.4, -0.26)),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: -40,
    mat: (-.55, .65),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Incline_Inner_Biceps_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.28, .42, .36),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.14, .86, .47),
      elbow: Vector3(-1, -.2, -.1),
      ankle: Vector3(.42, .09, .2),
    ),
    handVia: Vector3(-.06, .65, .47),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.55, .65),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Seated_Dumbbell_Inner_Biceps_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(.04, .48, .33),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(.18, .91, .46),
      elbow: Vector3(-1, -.1, 0),
      ankle: Vector3(.42, .09, .15),
    ),
    handVia: Vector3(.25, .7, .43),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.45, .7),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..seat()
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Two-Arm_Dumbbell_Preacher_Curl': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.42, .64, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.26, 1.08, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    handVia: Vector3(.49, .9, .17),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.4, .7),
    gear: (stage, body) {
      stage
        ..seat(x: -.1)
        ..box(Vector3(.4, .28, 0), Vector3(.09, .56, .12), Tone.frame)
        ..box(
          Vector3(.25, .69, 0),
          Vector3(.4, .07, .5),
          Tone.pad,
          angle: -45,
          behind: false,
        )
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Preacher_Hammer_Dumbbell_Curl': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.42, .64, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.26, 1.08, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    handVia: Vector3(.49, .9, .17),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.4, .7),
    gear: (stage, body) {
      stage
        ..seat(x: -.1)
        ..box(Vector3(.4, .28, 0), Vector3(.09, .56, .12), Tone.frame)
        ..box(
          Vector3(.25, .69, 0),
          Vector3(.4, .07, .5),
          Tone.pad,
          angle: -45,
          behind: false,
        )
        ..dumbbells(body);
    },
  ),
  'Reverse_Barbell_Preacher_Curls': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.42, .64, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.26, 1.08, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    handVia: Vector3(.49, .9, .17),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.4, .7),
    gear: (stage, body) {
      stage
        ..seat(x: -.1)
        ..box(Vector3(.4, .28, 0), Vector3(.09, .56, .12), Tone.frame)
        ..box(
          Vector3(.25, .69, 0),
          Vector3(.4, .07, .5),
          Tone.pad,
          angle: -45,
          behind: false,
        )
        ..barbell(body.rightHand, half: .5, plate: .12);
    },
  ),
  'One_Arm_Dumbbell_Preacher_Curl': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.42, .64, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
      left: Side(hand: Vector3(.22, .78, -.2), elbow: Vector3(-.4, 0, -1)),
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.26, 1.08, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
      left: Side(hand: Vector3(.22, .78, -.2), elbow: Vector3(-.4, 0, -1)),
    ),
    handVia: Vector3(.49, .9, .17),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.4, .7),
    gear: (stage, body) {
      stage
        ..seat(x: -.1)
        ..box(Vector3(.4, .28, 0), Vector3(.09, .56, .12), Tone.frame)
        ..box(
          Vector3(.25, .69, 0),
          Vector3(.4, .07, .5),
          Tone.pad,
          angle: -45,
          behind: false,
        )
        ..dumbbells(body, Vector3(0, 0, 1), false);
    },
  ),
  'Zottman_Preacher_Curl': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.42, .64, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.26, 1.08, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    handVia: Vector3(.49, .9, .17),
    out: 'Curl, then turn the palms',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.4, .7),
    gear: (stage, body) {
      final turn = 3.14 * ((body.reach - .75) / .25).clamp(0.0, 1.0);
      stage
        ..seat(x: -.1)
        ..box(Vector3(.4, .28, 0), Vector3(.09, .56, .12), Tone.frame)
        ..box(
          Vector3(.25, .69, 0),
          Vector3(.4, .07, .5),
          Tone.pad,
          angle: -45,
          behind: false,
        )
        ..dumbbells(
          body,
          Vector3(turn < 1.57 ? turn : 3.14 - turn, 0, 1.57 - turn)
            ..normalize(),
        );
    },
  ),
  'Cable_Preacher_Curl': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.42, .64, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.26, 1.08, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    handVia: Vector3(.49, .9, .17),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.4, 1.2),
    gear: (stage, body) {
      stage
        ..seat(x: -.1)
        ..box(Vector3(.4, .28, 0), Vector3(.09, .56, .12), Tone.frame)
        ..box(
          Vector3(.25, .69, 0),
          Vector3(.4, .07, .5),
          Tone.pad,
          angle: -45,
          behind: false,
        )
        ..cable(.95, .15, [body.hands], tall: 1.6)
        ..handle(body.hands, .28);
    },
  ),
  'Machine_Preacher_Curls': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.42, .64, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.26, 1.08, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    handVia: Vector3(.49, .9, .17),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.4, 1.05),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..seat(x: -.1)
        ..box(Vector3(.4, .28, 0), Vector3(.09, .56, .12), Tone.frame)
        ..box(
          Vector3(.25, .69, 0),
          Vector3(.4, .07, .5),
          Tone.pad,
          angle: -45,
          behind: false,
        )
        ..tower(.85, 1.3)
        ..rod(
          Vector3(.8, .62, 0),
          Vector3(.2, .73, 0),
          radius: .02,
          tone: Tone.frame,
        );
      for (final side in [1.0, -1.0]) {
        stage.rod(
          Vector3(.2, .73, .3 * side),
          Vector3(body.hands.x, body.hands.y, .3 * side),
          radius: .018,
          tone: Tone.frame,
        );
      }
      stage
        ..rod(
          Vector3(.2, .73, -.3),
          Vector3(.2, .73, .3),
          radius: .022,
          tone: Tone.frame,
        )
        ..handle(body.hands, .3);
    },
  ),
  'Machine_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.27, 1.08, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 15,
      hand: Vector3(.5, .66, .17),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(.25, .09, .24),
    ),
    handVia: Vector3(.49, .9, .17),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.4, 1.05),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..seat(x: -.1)
        ..box(Vector3(.4, .28, 0), Vector3(.09, .56, .12), Tone.frame)
        ..box(
          Vector3(.25, .69, 0),
          Vector3(.4, .07, .5),
          Tone.pad,
          angle: -45,
          behind: false,
        )
        ..tower(.85, 1.3)
        ..rod(
          Vector3(.8, .62, 0),
          Vector3(.2, .73, 0),
          radius: .02,
          tone: Tone.frame,
        );
      for (final side in [1.0, -1.0]) {
        stage.rod(
          Vector3(.2, .73, .3 * side),
          Vector3(body.hands.x, body.hands.y, .3 * side),
          radius: .018,
          tone: Tone.frame,
        );
      }
      stage
        ..rod(
          Vector3(.2, .73, -.3),
          Vector3(.2, .73, .3),
          radius: .022,
          tone: Tone.frame,
        )
        ..handle(body.hands, .3);
    },
  ),
  'Barbell_Curls_Lying_Against_An_Incline': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.24, .38, .2),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.42, .8, .2),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    handVia: Vector3(.46, .58, .2),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-.85, .7),
    gear: (stage, body) {
      stage
        ..chestPad(body)
        ..barbell(body.rightHand, half: .75, plate: .14);
    },
  ),
  'Dumbbell_Prone_Incline_Curl': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.24, .38, .22),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.42, .8, .22),
      elbow: Vector3(-1, -.3, 0),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    handVia: Vector3(.46, .58, .22),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-.85, .7),
    gear: (stage, body) {
      stage
        ..chestPad(body)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Lying_High_Bench_Barbell_Curl': Motion(
    start: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.08, .4, .17),
      elbow: Vector3(-1, 0, 0),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.24, .84, .17),
      elbow: Vector3(-1, 0, 0),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    handVia: Vector3(.33, .64, .17),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-1.4, .55),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..box(Vector3(-.75, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.15, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.45, .815, 0), Vector3(.98, .07, .28), Tone.pad)
        ..barbell(body.rightHand, half: .75, plate: .14);
    },
  ),
  'Standing_One-Arm_Dumbbell_Curl_Over_Incline_Bench': Motion(
    start: Pose(
      hip: Vector2(-.1, .92),
      lean: 18,
      hand: Vector3(.5, 1.0, .2),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(-.12, .09, .14),
      left: Side(hand: Vector3(.22, 1.1, -.24), elbow: Vector3(-.6, -.4, -1)),
    ),
    end: Pose(
      hip: Vector2(-.1, .92),
      lean: 18,
      hand: Vector3(.3, 1.42, .2),
      elbow: Vector3(-.2, -1, 0),
      ankle: Vector3(-.12, .09, .14),
      left: Side(hand: Vector3(.22, 1.1, -.24), elbow: Vector3(-.6, -.4, -1)),
    ),
    handVia: Vector3(.52, 1.26, .2),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.5, .95),
    gear: (stage, body) => stage
      ..box(Vector3(.62, .2, 0), Vector3(.1, .4, .2), Tone.frame)
      ..box(
        Vector3(.38, .82, 0),
        Vector3(1, .07, .5),
        Tone.pad,
        angle: -58,
        behind: false,
      )
      ..dumbbells(body, Vector3(0, 0, 1), false),
  ),
  'Seated_Close-Grip_Concentration_Barbell_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 40,
      hand: Vector3(.36, .4, .08),
      elbow: Vector3(-.6, -1, .2),
      ankle: Vector3(.34, .09, .3),
      knee: Vector3(1, .6, .8),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 40,
      hand: Vector3(.42, .84, .08),
      elbow: Vector3(-.6, -1, .2),
      ankle: Vector3(.34, .09, .3),
      knee: Vector3(1, .6, .8),
    ),
    handVia: Vector3(.56, .62, .08),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.45, .8),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..seat()
        ..barbell(body.rightHand, half: .5, plate: .14);
    },
  ),
  'Lying_Supine_Dumbbell_Curl': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.42, .3, .3),
      elbow: Vector3(0, -1, 0),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.22, .74, .27),
      elbow: Vector3(0, -1, 0),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(.47, .54, .3),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Lying_Cable_Curl': Motion(
    start: Pose(
      hip: Vector2(.2, .11),
      lean: -90,
      hand: Vector3(.22, .2, .16),
      elbow: Vector3(.4, -1, .1),
      ankle: Vector3(1.03, .12, .1),
      knee: Vector3(0, 1, .1),
      toes: 75,
    ),
    end: Pose(
      hip: Vector2(.2, .11),
      lean: -90,
      hand: Vector3(-.1, .5, .16),
      elbow: Vector3(.4, -1, .1),
      ankle: Vector3(1.03, .12, .1),
      knee: Vector3(0, 1, .1),
      toes: 75,
    ),
    handVia: Vector3(.13, .42, .16),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 35,
    mat: (-.75, 1.35),
    gear: (stage, body) => stage
      ..cable(1.12, .15, [body.hands], tall: 1.6)
      ..handle(body.hands, .3),
  ),
  'Lying_Close-Grip_Bar_Curl_On_High_Pulley': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .12),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.2, .86, .12),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.14, 1.06, .12),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 35,
    mat: (-1.15, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..cable(-.95, 2.02, [body.hands], arm: .8)
        ..handle(body.hands, .22);
    },
  ),
  'Band_Skull_Crusher': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .14),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.24, .93, .14),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.15, 1.08, .14),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-1, .98),
    gear: (stage, body) {
      final base = Vector3(-.85, .05, 0);
      stage
        ..flatBench()
        ..box(Vector3(-.85, .04, 0), Vector3(.2, .08, .4), Tone.frame)
        ..band(base, body.arms.first.tip)
        ..band(base, body.arms.last.tip)
        ..handle(body.hands, .2);
    },
  ),
  'Cable_Lying_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .1),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.24, .93, .1),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.15, 1.08, .1),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-1.05, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..cable(-.85, .15, [body.hands], tall: 1.6)
        ..handle(body.hands, .2);
    },
  ),
  'Low_Cable_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.24, .9, .08),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .12),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.15, 1.07, .1),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: 35,
    mat: (-1.05, .98),
    gear: (stage, body) {
      final knot = body.hands + Vector3(-.14, -.04, 0);
      stage
        ..flatBench()
        ..cable(-.85, .3, [knot], tall: 1.6)
        ..rope(body, knot);
    },
  ),
  'Chain_Handle_Extension': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .18),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.24, .93, .18),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.15, 1.08, .18),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage.flatBench();
      for (final arm in body.arms) {
        final hand = arm.tip;
        stage
          ..rod(
            hand - Vector3(0, 0, .06),
            hand + Vector3(0, 0, .06),
            radius: .018,
            tone: Tone.pad,
          )
          ..rod(
            hand,
            Vector3(hand.x - .04, 0, hand.z + .12 * hand.z.sign),
            radius: .025,
          );
      }
    },
  ),
  'Dumbbell_Tricep_Extension_-Pronated_Grip': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .2),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.24, .9, .2),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.15, 1.08, .2),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Lying_Close-Grip_Barbell_Triceps_Extension_Behind_The_Head': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .1),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.4, .8, .1),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.26, 1.05, .1),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..barbell(body.rightHand, half: .75, plate: .14);
    },
  ),
  'Lying_Close-Grip_Barbell_Triceps_Press_To_Chin': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .1),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.1, .84, .1),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.08, 1.02, .1),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..barbell(body.rightHand, half: .75, plate: .14);
    },
  ),
  'One_Arm_Supinated_Dumbbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .18),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
      left: Side(hand: Vector3(.1, .82, .12), elbow: Vector3(.4, .3, -1)),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.24, .9, .1),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
      left: Side(hand: Vector3(.1, .82, .12), elbow: Vector3(.4, .3, -1)),
    ),
    handVia: Vector3(-.15, 1.08, .18),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(0, 0, 1), false);
    },
  ),
  'One_Arm_Pronated_Dumbbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.12, .18),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
      left: Side(hand: Vector3(.1, .82, .12), elbow: Vector3(.4, .3, -1)),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.14, .84, -.02),
      elbow: Vector3(1, .3, .1),
      ankle: Vector3(.86, .09, .19),
      left: Side(hand: Vector3(.1, .82, .12), elbow: Vector3(.4, .3, -1)),
    ),
    handVia: Vector3(-.1, 1.05, .1),
    out: 'Lower',
    back: 'Extend',
    yaw: 35,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(0, 0, 1), false);
    },
  ),
  'Tate_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.1, .16),
      elbow: Vector3(.3, -.2, 1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.04, .76, .08),
      elbow: Vector3(.3, -.2, 1),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Lower',
    back: 'Extend',
    yaw: 60,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'JM_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.11, .17),
      elbow: Vector3(1, -.3, .25),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.06, .8, .17),
      elbow: Vector3(1, -.3, .25),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..barbell(body.rightHand);
    },
  ),
  'Decline_EZ_Bar_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.04, 1.02, .13),
      elbow: Vector3(1, .5, .1),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    end: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.33, .75, .13),
      elbow: Vector3(1, .5, .1),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    handVia: Vector3(-.22, .96, .13),
    out: 'Lower',
    back: 'Extend',
    yaw: 45,
    mat: (-.7, 1.2),
    gear: (stage, body) {
      stage
        ..declineBench(body)
        ..barbell(body.rightHand, half: .5, plate: .12);
    },
  ),
  'Decline_Dumbbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.04, 1.02, .19),
      elbow: Vector3(1, .5, .1),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    end: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.32, .73, .19),
      elbow: Vector3(1, .5, .1),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    handVia: Vector3(-.22, .96, .19),
    out: 'Lower',
    back: 'Extend',
    yaw: 45,
    mat: (-.7, 1.2),
    gear: (stage, body) {
      stage
        ..declineBench(body)
        ..dumbbells(body);
    },
  ),
  'Decline_Close-Grip_Bench_To_Skull_Crusher': Motion(
    start: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.04, 1.02, .15),
      elbow: Vector3(1, -.1, .2),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    steps: [
      Pose(
        hip: Vector2(.42, .6),
        lean: -105,
        hand: Vector3(.1, .7, .15),
        elbow: Vector3(1, -.7, .2),
        ankle: Vector3(.98, .36, .12),
        knee: Vector3(0, 1, .2),
        toes: 30,
      ),
      Pose(
        hip: Vector2(.42, .6),
        lean: -105,
        hand: Vector3(-.04, 1.01, .15),
        elbow: Vector3(1, -.1, .2),
        ankle: Vector3(.98, .36, .12),
        knee: Vector3(0, 1, .2),
        toes: 30,
      ),
      Pose(
        hip: Vector2(.42, .6),
        lean: -105,
        hand: Vector3(-.22, .95, .15),
        elbow: Vector3(1, .4, .1),
        ankle: Vector3(.98, .36, .12),
        knee: Vector3(0, 1, .2),
        toes: 30,
      ),
    ],
    end: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.33, .75, .15),
      elbow: Vector3(1, .5, .1),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    out: 'Press, then lower to the head',
    back: 'Then the other way',
    yaw: 45,
    mat: (-.7, 1.2),
    gear: (stage, body) {
      stage
        ..declineBench(body)
        ..barbell(body.rightHand, half: .5, plate: .12);
    },
  ),
  'Incline_Barbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.38, 1.39, .14),
      elbow: Vector3(1, .5, .1),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.66, 1.17, .14),
      elbow: Vector3(1, .5, .1),
      ankle: Vector3(.42, .09, .2),
    ),
    handVia: Vector3(-.54, 1.35, .14),
    out: 'Lower',
    back: 'Extend',
    yaw: -40,
    mat: (-.8, .65),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..barbell(body.rightHand, half: .75, plate: .14);
    },
  ),
  'Cable_Incline_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.42, 1.26, .08),
      elbow: Vector3(1, .8, .1),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(.04, 1.17, .1),
      elbow: Vector3(1, .8, .1),
      ankle: Vector3(.42, .09, .2),
    ),
    handVia: Vector3(-.12, 1.34, .09),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-1.2, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..cable(-1, 2.02, [body.hands])
        ..handle(body.hands, .18);
    },
  ),
  'Close-Grip_EZ-Bar_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.11, .11),
      elbow: Vector3(.6, -.8, .25),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.15, .75, .11),
      elbow: Vector3(.6, -.8, .25),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..barbell(body.rightHand, half: .5, plate: .12);
    },
  ),
  'Smith_Machine_Close-Grip_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.08, 1.1, .17),
      elbow: Vector3(.6, -.8, .25),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.08, .75, .17),
      elbow: Vector3(.6, -.8, .25),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.32, .98),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(.08)
        ..flatBench()
        ..barbell(body.rightHand);
    },
  ),
  'Bench_Press_with_Chains': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.05, .38),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.1, .69, .38),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.32, .98),
    matWidth: 1.1,
    gear: (stage, body) {
      stage
        ..flatBench()
        ..ties(body.rightHand, chains: true)
        ..barbell(body.rightHand);
    },
  ),
  'Reverse_Band_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.05, .38),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.1, .69, .38),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.32, .98),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..flatBench()
        ..ties(body.rightHand, up: true)
        ..barbell(body.rightHand);
    },
  ),
  'Board_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.05, .38),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.09, .81, .38),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..box(
          body.at(.17, .165, 0),
          Vector3(.3, .1, .13),
          Tone.steel,
          behind: false,
        )
        ..barbell(body.rightHand);
    },
  ),
  'Pin_Presses': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.08, .83, .36),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.06, .36),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    yaw: 60,
    mat: (-.32, .98),
    matWidth: 1.2,
    gear: (stage, body) {
      stage.flatBench();
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.08, .4, .5 * side),
          Vector3(.5, .8, .07),
          Tone.frame,
          behind: stage.depthOf(Vector3(0, 0, side)) < 0,
        );
      }
      stage.barbell(body.rightHand);
    },
  ),
  'Floor_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(0, .62, .3),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
    ),
    end: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(.09, .37, .36),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.45, 1.05),
    matWidth: 1.1,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Floor_Press_with_Chains': Motion(
    start: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(0, .62, .3),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
    ),
    end: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(.09, .37, .36),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.45, 1.05),
    matWidth: 1.1,
    gear: (stage, body) {
      stage
        ..ties(body.rightHand, chains: true)
        ..barbell(body.rightHand);
    },
  ),
  'Dumbbell_Floor_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(0, .64, .2),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
    ),
    end: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(.08, .35, .42),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.45, 1.05),
    matWidth: 1.1,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'One_Arm_Floor_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(0, .64, .2),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
      left: Side(hand: Vector3(.25, .05, -.62), elbow: Vector3(0, 0, -1)),
    ),
    end: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(.08, .35, .42),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
      left: Side(hand: Vector3(.25, .05, -.62), elbow: Vector3(0, 0, -1)),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.45, 1.05),
    matWidth: 1.3,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1), false),
  ),
  'Close-Grip_Dumbbell_Press': Motion(
    start: Pose(
      hip: Vector2(.42, .4),
      lean: -70,
      hand: Vector3(-.04, 1.1, .05),
      elbow: Vector3(.5, -.5, 1),
      ankle: Vector3(.85, .09, .15),
    ),
    end: Pose(
      hip: Vector2(.42, .4),
      lean: -70,
      hand: Vector3(.04, .82, .05),
      elbow: Vector3(.5, -.5, 1),
      ankle: Vector3(.85, .09, .15),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 35,
    mat: (-.7, 1.05),
    matWidth: 1.1,
    gear: (stage, body) => stage
      ..crossBench(0, .42)
      ..dumbbell(body.hands + Vector3(0, .05, 0), Vector3(0, 1, 0)),
  ),
  'Supine_Chest_Throw': Motion(
    start: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(.08, .43, .1),
      elbow: Vector3(.4, -.5, 1),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
    ),
    end: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(0, .63, .1),
      elbow: Vector3(.4, -.5, 1),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
    ),
    out: 'Throw up',
    back: 'Catch',
    liftsFirst: true,
    yaw: 45,
    mat: (-.45, 1.05),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(
            0,
            .07 + (body.reach > .7 ? (body.reach - .7) * 1.3 : 0.0),
            0,
          ),
      .12,
    ),
  ),
  'Close-Grip_Push-Up_off_of_a_Dumbbell': Motion(
    start: Pose(
      hip: Vector2(-.027, .547),
      lean: 64,
      hand: Vector3(.46, .27, .05),
      elbow: Vector3(-1, .3, .3),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(.04, .35),
      lean: 78,
      hand: Vector3(.46, .27, .05),
      elbow: Vector3(-1, .3, .3),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-.95, .9),
    gear: (stage, body) =>
        stage.dumbbell(Vector3(.46, .15, 0), Vector3(0, 1, 0)),
  ),
  'Incline_Push-Up_Close-Grip': Motion(
    start: Pose(
      hip: Vector2(-.12, .671),
      lean: 53.6,
      hand: Vector3(.36, .45, .09),
      elbow: Vector3(-1, .3, .3),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(-.011, .471),
      lean: 69,
      hand: Vector3(.36, .45, .09),
      elbow: Vector3(-1, .3, .3),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-.95, .7),
    matWidth: 1.1,
    gear: (stage, body) => stage.crossBench(.4, .41),
  ),
  'Body-Up': Motion(
    start: Pose(
      hip: Vector2(.054, .3),
      lean: 82,
      hand: Vector3(.8, .06, .17),
      elbow: Vector3(-1, -1, .1),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(.034, .378),
      lean: 76,
      hand: Vector3(.8, .06, .17),
      elbow: Vector3(-1, -1, .1),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Push up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.95, 1),
    gear: (stage, body) {},
  ),
  'Body_Tricep_Press': Motion(
    start: Pose(
      hip: Vector2(-.3, .89),
      lean: 32,
      hand: Vector3(.42, 1.1, .17),
      elbow: Vector3(0, -1, .1),
      ankle: Vector3(-.75, .16, .1),
      knee: Vector3(0, -1, .1),
      toes: -50,
    ),
    end: Pose(
      hip: Vector2(-.17, .79),
      lean: 42,
      hand: Vector3(.42, 1.1, .17),
      elbow: Vector3(.2, -1, .1),
      ankle: Vector3(-.75, .16, .1),
      knee: Vector3(0, -1, .1),
      toes: -50,
    ),
    out: 'Lower',
    back: 'Push back',
    yaw: -30,
    mat: (-1, .8),
    matWidth: 1.3,
    gear: (stage, body) {
      stage.rod(Vector3(.42, 1.1, -.55), Vector3(.42, 1.1, .55), radius: .016);
      for (final side in [1.0, -1.0]) {
        stage
          ..box(
            Vector3(.42, .65, .56 * side),
            Vector3(.07, 1.3, .06),
            Tone.frame,
            behind: false,
          )
          ..box(
            Vector3(.42, .03, .56 * side),
            Vector3(.6, .06, .08),
            Tone.frame,
          );
      }
    },
  ),
  'Ring_Dips': Motion(
    start: Pose(
      hip: Vector2(-.03, 1.07),
      lean: 3,
      hand: Vector3(0, 1.07, .27),
      elbow: Vector3(-1, .2, .3),
      ankle: Vector3(-.3, .45, .1),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(-.05, .81),
      lean: 8,
      hand: Vector3(0, 1.07, .3),
      elbow: Vector3(-1, .2, .3),
      ankle: Vector3(-.33, .19, .1),
      toes: -60,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: 35,
    mat: (-.6, .5),
    gear: (stage, body) {
      for (final arm in body.arms) {
        final hand = arm.tip;
        stage
          ..rod(
            Vector3(0, 2.3, hand.z),
            hand + Vector3(0, .16, 0),
            radius: .009,
            tone: Tone.pad,
          )
          ..rod(
            hand - Vector3(0, 0, .07),
            hand + Vector3(0, 0, .07),
            radius: .016,
          );
        for (final side in [1.0, -1.0]) {
          stage.rod(
            hand + Vector3(0, 0, .07 * side),
            hand + Vector3(0, .16, .02 * side),
            radius: .014,
          );
        }
      }
      stage.rod(
        Vector3(0, 2.3, -.6),
        Vector3(0, 2.3, .6),
        radius: .025,
        tone: Tone.frame,
      );
    },
  ),
  'Weighted_Bench_Dip': Motion(
    start: Pose(
      hip: Vector2(.06, .48),
      lean: 2,
      hand: Vector3(-.12, .45, .26),
      elbow: Vector3(-1, .3, .1),
      ankle: Vector3(.88, .52, .1),
      knee: Vector3(0, 1, .1),
      toes: 80,
    ),
    end: Pose(
      hip: Vector2(.12, .26),
      lean: 6,
      hand: Vector3(-.12, .45, .26),
      elbow: Vector3(-1, .3, .1),
      ankle: Vector3(.88, .52, .1),
      knee: Vector3(0, 1, .1),
      toes: 80,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-.55, 1.3),
    matWidth: 1.1,
    gear: (stage, body) => stage
      ..crossBench(-.24, .42)
      ..crossBench(.98, .42)
      ..disc(
        body.legs.first.root * .25 +
            body.legs.last.root * .25 +
            body.legs.first.joint * .25 +
            body.legs.last.joint * .25 +
            Vector3(0, .1, 0),
        .17,
        .045,
        axis: Vector3(0, 1, 0),
      ),
  ),
  'Dip_Machine': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 6,
      hand: Vector3(.12, .84, .28),
      elbow: Vector3(-1, .3, .3),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 6,
      hand: Vector3(.1, .54, .28),
      elbow: Vector3(-1, .3, .3),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Push down',
    back: 'Let up',
    liftsFirst: true,
    mat: (-.65, .7),
    matWidth: 1,
    gear: (stage, body) {
      stage.seat();
      stage
        ..tower(-.5, 1.4)
        ..rod(
          Vector3(-.45, 1.0, -.42),
          Vector3(-.45, 1.0, .42),
          radius: .025,
          tone: Tone.frame,
        );
      for (final arm in body.arms) {
        final z = .4 * arm.tip.z.sign;
        stage
          ..rod(
            Vector3(-.45, 1.0, z),
            Vector3(arm.tip.x + .08, arm.tip.y, z),
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(arm.tip, Vector3(arm.tip.x, arm.tip.y, z), radius: .016);
      }
    },
  ),
  'Kettlebell_Overhead_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.25, 1.55, .05),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .05),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(-.18, 1.8, .05),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    gear: (stage, body) {
      final arm = body.arms.first;
      final along = (arm.tip - arm.joint)
        ..z = 0
        ..normalize();
      stage.kettlebell(body.hands, along);
    },
  ),
  'Standing_Overhead_Barbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.23, 1.54, .13),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.92, .13),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(-.18, 1.79, .13),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    gear: (stage, body) => stage.barbell(body.rightHand, half: .75, plate: .14),
  ),
  'Standing_One-Arm_Dumbbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.22, 1.57, .08),
      elbow: Vector3(1, 1, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .17),
      elbow: Vector3(1, 1, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    handVia: Vector3(-.18, 1.81, .13),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    gear: (stage, body) => stage.dumbbells(body, null, false),
  ),
  'Dumbbell_One-Arm_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(-.22, 1.16, .08),
      elbow: Vector3(1, 1, .3),
      ankle: Vector3(.42, .09, .15),
      left: Side(hand: Vector3(.2, .62, -.24), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(0, 1.52, .17),
      elbow: Vector3(1, 1, .3),
      ankle: Vector3(.42, .09, .15),
      left: Side(hand: Vector3(.2, .62, -.24), elbow: Vector3(-1, 0, -.6)),
    ),
    handVia: Vector3(-.18, 1.4, .13),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..dumbbells(body, null, false);
    },
  ),
  'Standing_Low-Pulley_One-Arm_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.22, 1.57, .08),
      elbow: Vector3(1, 1, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .17),
      elbow: Vector3(1, 1, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    handVia: Vector3(-.18, 1.81, .13),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-1, .4),
    gear: (stage, body) => stage
      ..cable(-.7, .15, [body.rightHand], tall: 1.6)
      ..rod(
        body.rightHand - Vector3(0, 0, .06),
        body.rightHand + Vector3(0, 0, .06),
        radius: .016,
      ),
  ),
  'Standing_Towel_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.25, 1.55, .05),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .05),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(-.18, 1.8, .05),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.6, .4),
    gear: (stage, body) => stage
      ..rod(
        body.hands,
        Vector3(-.34, .75 + .3 * body.reach, 0),
        radius: .02,
        tone: Tone.pad,
      ),
  ),
  'Speed_Band_Overhead_Triceps': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.23, 1.54, .1),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.92, .12),
      elbow: Vector3(1, .8, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(-.18, 1.79, .11),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.6, .4),
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage.band(Vector3(-.3, .04, .08 * arm.tip.z.sign), arm.tip);
      }
      stage
        ..box(Vector3(-.3, .03, 0), Vector3(.2, .06, .4), Tone.frame)
        ..handle(body.hands, .18);
    },
  ),
  'Sled_Overhead_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(-.02, .88),
      lean: 14,
      hand: Vector3(-.1, 1.6, .08),
      elbow: Vector3(1, 1, .1),
      ankle: Vector3(.28, .09, .12),
      left: Side(ankle: Vector3(-.36, .15, -.12), toes: -40),
    ),
    end: Pose(
      hip: Vector2(-.02, .88),
      lean: 14,
      hand: Vector3(.35, 1.8, .12),
      elbow: Vector3(1, 1, .1),
      ankle: Vector3(.28, .09, .12),
      left: Side(ankle: Vector3(-.36, .15, -.12), toes: -40),
    ),
    handVia: Vector3(.08, 1.84, .1),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-1.95, .65),
    matWidth: 0.9,
    gear: (stage, body) {
      stage.sled(-1.5);
      for (final arm in body.arms) {
        stage.rod(
          Vector3(-1.15, .12, .1 * arm.tip.z.sign),
          arm.tip,
          radius: .008,
        );
      }
    },
  ),
  'Kneeling_Cable_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(-.22, .52),
      lean: 52,
      hand: Vector3(.24, 1.06, .1),
      elbow: Vector3(1, -.6, .1),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
    ),
    end: Pose(
      hip: Vector2(-.22, .52),
      lean: 52,
      hand: Vector3(.7, .74, .12),
      elbow: Vector3(1, -.6, .1),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
    ),
    handVia: Vector3(.52, 1.0, .11),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-1.3, .85),
    matWidth: 1.1,
    gear: (stage, body) => stage
      ..crossBench(.36, .56)
      ..cable(-1.05, 2.02, [body.hands])
      ..handle(body.hands, .16),
  ),
  'Standing_Bent-Over_Two-Arm_Dumbbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(0, .7, .22),
      elbow: Vector3(-1, 1, .1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(-.28, .92, .22),
      elbow: Vector3(-1, 1, .1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(-.18, .76, .22),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: 35,
    mat: (-.55, .65),
    gear: (stage, body) => stage.dumbbells(body),
  ),
  'Standing_Bent-Over_One-Arm_Dumbbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(0, .7, .22),
      elbow: Vector3(-1, 1, .1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.12, .54, -.16), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(-.28, .92, .22),
      elbow: Vector3(-1, 1, .1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.12, .54, -.16), elbow: Vector3(-1, 0, -.6)),
    ),
    handVia: Vector3(-.18, .76, .22),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: 35,
    mat: (-.55, .65),
    gear: (stage, body) => stage.dumbbells(body, null, false),
  ),
  'Seated_Bent-Over_Two-Arm_Dumbbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 70,
      hand: Vector3(.2, .43, .24),
      elbow: Vector3(-1, 1, .1),
      ankle: Vector3(.42, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 70,
      hand: Vector3(-.08, .66, .24),
      elbow: Vector3(-1, 1, .1),
      ankle: Vector3(.42, .09, .12),
    ),
    handVia: Vector3(.02, .5, .24),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: 35,
    mat: (-.45, .85),
    gear: (stage, body) {
      stage
        ..seat()
        ..dumbbells(body);
    },
  ),
  'Seated_Bent-Over_One-Arm_Dumbbell_Triceps_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 70,
      hand: Vector3(.2, .43, .24),
      elbow: Vector3(-1, 1, .1),
      ankle: Vector3(.42, .09, .12),
      left: Side(hand: Vector3(.42, .5, -.2), elbow: Vector3(-.4, .3, -1)),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 70,
      hand: Vector3(-.08, .66, .24),
      elbow: Vector3(-1, 1, .1),
      ankle: Vector3(.42, .09, .12),
      left: Side(hand: Vector3(.42, .5, -.2), elbow: Vector3(-.4, .3, -1)),
    ),
    handVia: Vector3(.02, .5, .24),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: 35,
    mat: (-.45, .85),
    gear: (stage, body) {
      stage
        ..seat()
        ..dumbbells(body, null, false);
    },
  ),
  'Seated_Palm-Up_Barbell_Wrist_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: -50,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: 42,
    ),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.45, .8),
    gear: (stage, body) {
      final palm = (body.palms.first + body.palms.last) * .5;
      stage
        ..seat()
        ..barbell(palm, half: .6, plate: .13);
    },
  ),
  'Seated_Palms-Down_Barbell_Wrist_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .17),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: -55,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .17),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: 30,
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.45, .8),
    gear: (stage, body) {
      final palm = (body.palms.first + body.palms.last) * .5;
      stage
        ..seat()
        ..barbell(palm, half: .6, plate: .13);
    },
  ),
  'Seated_Dumbbell_Palms-Up_Wrist_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: -50,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: 42,
    ),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.45, .8),
    gear: (stage, body) {
      stage.seat();
      for (final palm in body.palms) {
        stage.dumbbell(palm, Vector3(0, 0, 1));
      }
    },
  ),
  'Seated_Dumbbell_Palms-Down_Wrist_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: -55,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: 30,
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.45, .8),
    gear: (stage, body) {
      stage.seat();
      for (final palm in body.palms) {
        stage.dumbbell(palm, Vector3(0, 0, 1));
      }
    },
  ),
  'Seated_One-Arm_Dumbbell_Palms-Up_Wrist_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: -50,
      left: Side(hand: Vector3(.4, .68, -.2), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: 42,
      left: Side(hand: Vector3(.4, .68, -.2), elbow: Vector3(-1, 0, -.6)),
    ),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.45, .8),
    gear: (stage, body) {
      stage.seat();
      for (final palm in body.palms.take(1)) {
        stage.dumbbell(palm, Vector3(0, 0, 1));
      }
    },
  ),
  'Seated_One-Arm_Dumbbell_Palms-Down_Wrist_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: -55,
      left: Side(hand: Vector3(.4, .68, -.2), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: 30,
      left: Side(hand: Vector3(.4, .68, -.2), elbow: Vector3(-1, 0, -.6)),
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.45, .8),
    gear: (stage, body) {
      stage.seat();
      for (final palm in body.palms.take(1)) {
        stage.dumbbell(palm, Vector3(0, 0, 1));
      }
    },
  ),
  'Seated_Two-Arm_Palms-Up_Low-Pulley_Wrist_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: -50,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 28,
      hand: Vector3(.5, .62, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(.42, .09, .13),
      wrist: 42,
    ),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.45, 1.2),
    gear: (stage, body) {
      final palm = (body.palms.first + body.palms.last) * .5;
      stage
        ..seat()
        ..cable(.95, .15, [palm], tall: 1.6)
        ..handle(palm, .25);
    },
  ),
  'Palms-Up_Barbell_Wrist_Curl_Over_A_Bench': Motion(
    start: Pose(
      hip: Vector2(-.22, .52),
      lean: 20,
      hand: Vector3(.5, .52, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      wrist: -50,
    ),
    end: Pose(
      hip: Vector2(-.22, .52),
      lean: 20,
      hand: Vector3(.5, .52, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      wrist: 42,
    ),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.95, .8),
    matWidth: 1.1,
    gear: (stage, body) {
      final palm = (body.palms.first + body.palms.last) * .5;
      stage
        ..crossBench(.3, .47)
        ..barbell(palm, half: .6, plate: .13);
    },
  ),
  'Palms-Down_Wrist_Curl_Over_A_Bench': Motion(
    start: Pose(
      hip: Vector2(-.22, .52),
      lean: 20,
      hand: Vector3(.5, .52, .17),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      wrist: -55,
    ),
    end: Pose(
      hip: Vector2(-.22, .52),
      lean: 20,
      hand: Vector3(.5, .52, .17),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      wrist: 30,
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.95, .8),
    matWidth: 1.1,
    gear: (stage, body) {
      final palm = (body.palms.first + body.palms.last) * .5;
      stage
        ..crossBench(.3, .47)
        ..barbell(palm, half: .6, plate: .13);
    },
  ),
  'Palms-Up_Dumbbell_Wrist_Curl_Over_A_Bench': Motion(
    start: Pose(
      hip: Vector2(-.22, .52),
      lean: 20,
      hand: Vector3(.5, .52, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      wrist: -50,
    ),
    end: Pose(
      hip: Vector2(-.22, .52),
      lean: 20,
      hand: Vector3(.5, .52, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      wrist: 42,
    ),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.95, .8),
    matWidth: 1.1,
    gear: (stage, body) {
      stage.crossBench(.3, .47);
      for (final palm in body.palms) {
        stage.dumbbell(palm, Vector3(0, 0, 1));
      }
    },
  ),
  'Palms-Down_Dumbbell_Wrist_Curl_Over_A_Bench': Motion(
    start: Pose(
      hip: Vector2(-.22, .52),
      lean: 20,
      hand: Vector3(.5, .52, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      wrist: -55,
    ),
    end: Pose(
      hip: Vector2(-.22, .52),
      lean: 20,
      hand: Vector3(.5, .52, .13),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.62, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      wrist: 30,
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.95, .8),
    matWidth: 1.1,
    gear: (stage, body) {
      stage.crossBench(.3, .47);
      for (final palm in body.palms) {
        stage.dumbbell(palm, Vector3(0, 0, 1));
      }
    },
  ),
  'Finger_Curls': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .95, .22),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      wrist: 0,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .95, .22),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      wrist: 60,
    ),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    gear: (stage, body) {
      final palm = (body.palms.first + body.palms.last) * .5;
      stage.barbell(palm, half: .75, plate: .14);
    },
  ),
  'Wrist_Rotations_with_Straight_Bar': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .95, .22),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      wrist: -15,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .95, .22),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      wrist: 55,
    ),
    out: 'Roll up',
    back: 'Roll down',
    liftsFirst: true,
    yaw: -30,
    gear: (stage, body) {
      final palm = (body.palms.first + body.palms.last) * .5;
      stage.barbell(palm, half: .75, plate: .14);
    },
  ),
  'Standing_Palms-Up_Barbell_Behind_The_Back_Wrist_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.16, .93, .23),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      wrist: 5,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.16, .93, .23),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      wrist: -60,
    ),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 150,
    gear: (stage, body) {
      final palm = (body.palms.first + body.palms.last) * .5;
      stage.barbell(palm, half: .75, plate: .14);
    },
  ),
  'Wrist_Roller': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.5, 1.36, .1),
      elbow: Vector3(0, -.6, 1),
      ankle: Vector3(0, .09, .12),
      wrist: -30,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.5, 1.36, .1),
      elbow: Vector3(0, -.6, 1),
      ankle: Vector3(0, .09, .12),
      wrist: 30,
    ),
    out: 'Roll up',
    back: 'Roll down',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, .8),
    gear: (stage, body) {
      final palm = (body.palms.first + body.palms.last) * .5;
      stage
        ..handle(palm, .22)
        ..rod(palm, Vector3(palm.x, .35 + .6 * body.reach, 0), radius: .007)
        ..disc(Vector3(palm.x, .25 + .6 * body.reach, 0), .12, .04);
    },
  ),
  'Plate_Pinch': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, .89, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, .895, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Squeeze and hold',
    back: 'Keep holding',
    liftsFirst: true,
    yaw: -40,
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage.disc(arm.tip - Vector3(0, .17, 0), .17, .035);
      }
    },
  ),
  'Standing_Olympic_Plate_Hand_Squeeze': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, .89, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, .895, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Squeeze',
    back: 'Let slip a little',
    liftsFirst: true,
    yaw: -40,
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage.disc(arm.tip - Vector3(0, .19 - .035 * body.reach, 0), .17, .035);
      }
    },
  ),
  'Dumbbell_Lying_Pronation': Motion(
    start: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.04, .7, .44),
      elbow: Vector3(0, .8, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      left: Side(hand: Vector3(-.1, .66, -.2), elbow: Vector3(-1, .2, -.6)),
    ),
    end: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.04, .7, .44),
      elbow: Vector3(0, .8, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      left: Side(hand: Vector3(-.1, .66, -.2), elbow: Vector3(-1, .2, -.6)),
    ),
    out: 'Turn in',
    back: 'Turn out',
    liftsFirst: true,
    yaw: 40,
    mat: (-1.4, .5),
    matWidth: 0.9,
    gear: (stage, body) {
      final turn = 1.57 * body.reach;
      stage
        ..box(Vector3(-.75, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.15, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.45, .815, 0), Vector3(.98, .07, .28), Tone.pad)
        ..dumbbell(body.rightHand, Vector3(1.57 - turn, 0, turn)..normalize());
    },
  ),
  'Dumbbell_Lying_Supination': Motion(
    start: Pose(
      hip: Vector2(.4, .6),
      lean: -90,
      hand: Vector3(.24, .84, -.3),
      elbow: Vector3(1, .4, 0),
      ankle: Vector3(.95, .6, -.36),
      knee: Vector3(.3, 0, -1),
      roll: -90,
      left: Side(
        hand: Vector3(-.3, .53, -.05),
        elbow: Vector3(-.3, 0, -1),
        ankle: Vector3(.93, .5, -.3),
        knee: Vector3(.3, 0, -1),
      ),
    ),
    end: Pose(
      hip: Vector2(.4, .6),
      lean: -90,
      hand: Vector3(.24, .84, -.3),
      elbow: Vector3(1, .4, 0),
      ankle: Vector3(.95, .6, -.36),
      knee: Vector3(.3, 0, -1),
      roll: -90,
      left: Side(
        hand: Vector3(-.3, .53, -.05),
        elbow: Vector3(-.3, 0, -1),
        ankle: Vector3(.93, .5, -.3),
        knee: Vector3(.3, 0, -1),
      ),
    ),
    out: 'Turn up',
    back: 'Turn down',
    liftsFirst: true,
    yaw: 130,
    mat: (-.6, 1.1),
    matWidth: 0.9,
    gear: (stage, body) {
      final turn = 1.57 * body.reach;
      stage
        ..box(Vector3(-.16, .19, 0), Vector3(.08, .38, .26), Tone.frame)
        ..box(Vector3(.46, .19, 0), Vector3(.08, .38, .26), Tone.frame)
        ..box(Vector3(.2, .415, -.04), Vector3(1.2, .07, .36), Tone.pad)
        ..dumbbell(body.rightHand, Vector3(1.57 - turn, turn, 0)..normalize());
    },
  ),
  'Farmers_Walk': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 3,
      hand: Vector3(.02, .87, .29),
      elbow: Vector3(-1, 0, .2),
      ankle: Vector3(.28, .09, .1),
      toes: 10,
      left: Side(ankle: Vector3(-.3, .14, -.1), toes: -35),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 3,
        hand: Vector3(.02, .87, .29),
        elbow: Vector3(-1, 0, .2),
        ankle: Vector3(0, .09, .1),
        toes: 0,
        left: Side(ankle: Vector3(-.05, .2, -.1), toes: -20),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .92),
      lean: 3,
      hand: Vector3(.02, .87, .29),
      elbow: Vector3(-1, 0, .2),
      ankle: Vector3(-.3, .14, .1),
      toes: -35,
      left: Side(ankle: Vector3(.28, .09, -.1), toes: 10),
    ),
    out: 'Step',
    back: 'Step',
    yaw: -35,
    mat: (-.6, .6),
    gear: (stage, body) => stage.dumbbells(body),
  ),
  'Rickshaw_Carry': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 3,
      hand: Vector3(.02, .87, .32),
      elbow: Vector3(-1, 0, .2),
      ankle: Vector3(.28, .09, .1),
      toes: 10,
      left: Side(ankle: Vector3(-.3, .14, -.1), toes: -35),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 3,
        hand: Vector3(.02, .87, .32),
        elbow: Vector3(-1, 0, .2),
        ankle: Vector3(0, .09, .1),
        toes: 0,
        left: Side(ankle: Vector3(-.05, .2, -.1), toes: -20),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .92),
      lean: 3,
      hand: Vector3(.02, .87, .32),
      elbow: Vector3(-1, 0, .2),
      ankle: Vector3(-.3, .14, .1),
      toes: -35,
      left: Side(ankle: Vector3(.28, .09, -.1), toes: 10),
    ),
    out: 'Step',
    back: 'Step',
    yaw: -35,
    mat: (-.95, .95),
    matWidth: 1.1,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        final z = .36 * side;
        stage
          ..rod(
            Vector3(-.75, .72, z),
            Vector3(.75, .72, z),
            radius: .025,
            tone: Tone.frame,
          )
          ..rod(Vector3(0, .87, .3 * side), Vector3(0, .87, z), radius: .016)
          ..rod(Vector3(-.1, .72, z), Vector3(-.1, .87, z), radius: .014)
          ..rod(Vector3(.1, .72, z), Vector3(.1, .87, z), radius: .014)
          ..rod(Vector3(-.1, .87, z), Vector3(.1, .87, z), radius: .016);
        for (final x in [-.6, .6]) {
          stage.disc(Vector3(x, .72, .43 * side), .2, .06);
        }
      }
      for (final x in [-.75, .75]) {
        stage.rod(
          Vector3(x, .72, -.36),
          Vector3(x, .72, .36),
          radius: .025,
          tone: Tone.frame,
        );
      }
    },
  ),
  'Bottoms-Up_Clean_From_The_Hang_Position': Motion(
    start: Pose(
      hip: Vector2(-.2, .85),
      lean: 38,
      hand: Vector3(-.1, .72, .24),
      elbow: Vector3(-.4, .1, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(-.25, .8, -.35), elbow: Vector3(-1, .2, -.4)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.03, .93),
        lean: 5,
        hand: Vector3(.3, 1.02, .22),
        elbow: Vector3(-.7, -.5, .4),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
        left: Side(hand: Vector3(-.25, .8, -.35), elbow: Vector3(-1, .2, -.4)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.2, 1.36, .2),
      elbow: Vector3(-.1, -1, .3),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Swing to the shoulder',
    back: 'Swing back down',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .5),
    gear: (stage, body) {
      final up = ((body.reach - .3) / .7).clamp(0.0, 1.0);
      final angle = -1.57 + 3.14 * up;
      final x = 1 - (angle.abs() / 1.57);
      stage.kettlebell(
        body.rightHand,
        Vector3(x, angle / 1.57, 0)..normalize(),
      );
    },
  ),
};
