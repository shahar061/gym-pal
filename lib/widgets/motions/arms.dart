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
};
