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
};
