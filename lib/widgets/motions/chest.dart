import 'package:vector_math/vector_math_64.dart';

import '../lifter_body.dart';
import '../lifter_motion.dart';
import '../lifter_stage.dart';
import 'gear.dart';

final chestMotions = {
  'Barbell_Bench_Press_-_Medium_Grip': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.082, .38),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.13, .765, .38),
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
        ..barbell(body.rightHand);
    },
  ),
  'Incline_Dumbbell_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.3, 1.37, .2),
      elbow: Vector3(.35, -.8, .8),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.2, 1.02, .37),
      elbow: Vector3(.35, -.8, .8),
      ankle: Vector3(.42, .09, .2),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: -65,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Dumbbell_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.1, .22),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.1, .77, .4),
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
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Barbell_Incline_Bench_Press_-_Medium_Grip': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.3, 1.34, .38),
      elbow: Vector3(.35, -.8, .8),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.14, .92, .38),
      elbow: Vector3(.35, -.8, .8),
      ankle: Vector3(.42, .09, .2),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: -65,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..barbell(body.rightHand);
    },
  ),
  'Decline_Barbell_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.02, 1, .38),
      elbow: Vector3(.4, -.8, .75),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    end: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(.1, .69, .38),
      elbow: Vector3(.4, -.8, .75),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 50,
    mat: (-.55, 1.2),
    gear: (stage, body) {
      stage
        ..declineBench(body)
        ..barbell(body.rightHand);
    },
  ),
  'Machine_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.14, .95, .3),
      elbow: Vector3(-.6, -.4, .8),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.46, 1, .24),
      elbow: Vector3(-.6, -.4, .8),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Press',
    back: 'Let back',
    liftsFirst: true,
    mat: (-.65, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..tower(-.5, 1.7);
      stage.rod(
        Vector3(-.4, 1.6, -.46),
        Vector3(-.4, 1.6, .46),
        radius: .025,
        tone: Tone.frame,
      );
      for (final arm in body.arms) {
        final side = arm.tip.z.sign;
        stage
          ..rod(
            Vector3(-.4, 1.6, .44 * side),
            Vector3(arm.tip.x, arm.tip.y, .44 * side),
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(
            arm.tip,
            Vector3(arm.tip.x, arm.tip.y, .44 * side),
            radius: .014,
          );
      }
    },
  ),
  'Dumbbell_Flyes': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.1, .08),
      elbow: Vector3(.2, -1, .4),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.02, .66, .65),
      elbow: Vector3(.2, -1, .4),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(.01, .96, .47),
    out: 'Open up',
    back: 'Squeeze',
    yaw: 60,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Cable_Crossover': Motion(
    start: Pose(
      hip: Vector2(-.05, .94),
      lean: 12,
      hand: Vector3(.12, 1.5, .69),
      elbow: Vector3(-.6, -.6, .4),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.05, .94),
      lean: 12,
      hand: Vector3(.42, 1.05, .06),
      elbow: Vector3(-.6, -.6, .4),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.46, 1.28, .42),
    out: 'Squeeze',
    back: 'Open up',
    liftsFirst: true,
    yaw: -65,
    matWidth: 2.3,
    gear: (stage, body) => stage.towers(body, 1.95),
  ),
  'Butterfly': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.02, 1.05, .65),
      elbow: Vector3(0, -1, .2),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.42, 1.05, .08),
      elbow: Vector3(0, -1, .2),
      ankle: Vector3(.42, .09, .15),
    ),
    handVia: Vector3(.36, 1.05, .45),
    out: 'Squeeze',
    back: 'Open up',
    liftsFirst: true,
    mat: (-.65, .7),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..tower(-.5, 1.7);
      for (final arm in body.arms) {
        final hand = arm.tip;
        final top = Vector3(hand.x, 1.6, hand.z);
        stage
          ..rod(
            Vector3(-.4, 1.62, .12 * hand.z.sign),
            top,
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(top, hand - Vector3(0, .1, 0), radius: .018, tone: Tone.frame);
      }
    },
  ),
  'Dips_-_Chest_Version': Motion(
    start: Pose(
      hip: Vector2(-.07, 1.08),
      lean: 10,
      hand: Vector3(0, 1.07, .3),
      elbow: Vector3(-1, .2, .5),
      ankle: Vector3(-.35, .46, .1),
      toes: -60,
    ),
    end: Pose(
      hip: Vector2(-.15, .84),
      lean: 30,
      hand: Vector3(0, 1.07, .3),
      elbow: Vector3(-1, .2, .5),
      ankle: Vector3(-.43, .22, .1),
      toes: -60,
    ),
    out: 'Lower',
    back: 'Push up',
    mat: (-.6, .5),
    gear: (stage, body) => stage.dipBars(),
  ),
  'Pushups': Motion(
    start: Pose(
      hip: Vector2(0, .44),
      lean: 71.4,
      hand: Vector3(.48, .05, .28),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(.04, .22),
      lean: 86.6,
      hand: Vector3(.48, .05, .28),
      elbow: Vector3(-1, .3, .8),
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
  'Incline_Dumbbell_Flyes': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.3, 1.34, .08),
      elbow: Vector3(.35, -.8, .4),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.25, .95, .66),
      elbow: Vector3(.35, -.8, .4),
      ankle: Vector3(.42, .09, .2),
    ),
    handVia: Vector3(-.28, 1.22, .47),
    out: 'Open up',
    back: 'Squeeze',
    yaw: -65,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Decline_Dumbbell_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.02, 1, .22),
      elbow: Vector3(.4, -.8, .75),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    end: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(.1, .7, .4),
      elbow: Vector3(.4, -.8, .75),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 50,
    mat: (-.55, 1.2),
    gear: (stage, body) {
      stage
        ..declineBench(body)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Dumbbell_Bench_Press_with_Neutral_Grip': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.1, .2),
      elbow: Vector3(.8, -.8, .2),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.12, .77, .26),
      elbow: Vector3(.8, -.8, .2),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Straight-Arm_Dumbbell_Pullover': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.02, 1.08, .05),
      elbow: Vector3(-.3, .2, 1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.47, .7, .05),
      elbow: Vector3(-.3, .2, 1),
      ankle: Vector3(.86, .09, .19),
    ),
    handVia: Vector3(-.34, .97, .05),
    out: 'Lower',
    back: 'Pull over',
    yaw: 35,
    mat: (-.7, .98),
    gear: (stage, body) {
      final along = (body.hands - body.at(0, 0, 0)).normalized();
      stage
        ..flatBench()
        ..dumbbell(body.hands + along * .06, along);
    },
  ),
  'Wide-Grip_Barbell_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, .98, .52),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.1, .69, .52),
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
        ..barbell(body.rightHand, half: .96);
    },
  ),
  'Low_Cable_Crossover': Motion(
    start: Pose(
      hip: Vector2(-.05, .94),
      lean: 5,
      hand: Vector3(.05, 1.05, .56),
      elbow: Vector3(-.6, -.6, .4),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.05, .94),
      lean: 5,
      hand: Vector3(.5, 1.45, .06),
      elbow: Vector3(-.6, -.6, .4),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.37, 1.15, .42),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -65,
    matWidth: 2.3,
    gear: (stage, body) => stage.towers(body, .15),
  ),
  'Standing_Cable_Chest_Press': Motion(
    start: Pose(
      hip: Vector2(-.05, .9),
      lean: 10,
      hand: Vector3(.14, 1.28, .4),
      elbow: Vector3(-.8, -.1, .7),
      ankle: Vector3(.18, .09, .12),
      left: Side(ankle: Vector3(-.32, .13, -.12), toes: -30),
    ),
    end: Pose(
      hip: Vector2(-.05, .9),
      lean: 10,
      hand: Vector3(.56, 1.34, .1),
      elbow: Vector3(-.8, -.1, .7),
      ankle: Vector3(.18, .09, .12),
      left: Side(ankle: Vector3(-.32, .13, -.12), toes: -30),
    ),
    out: 'Press',
    back: 'Let back',
    liftsFirst: true,
    yaw: -60,
    mat: (-.6, .6),
    matWidth: 2.3,
    gear: (stage, body) => stage.towers(body, 1.3, x: -.35),
  ),
  'Smith_Machine_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.05, 1.06, .36),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.05, .7, .36),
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
        ..smithRails(.05)
        ..flatBench()
        ..barbell(body.rightHand);
    },
  ),
  'Smith_Machine_Incline_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.18, 1.29, .36),
      elbow: Vector3(.35, -.8, .8),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.18, .95, .36),
      elbow: Vector3(.35, -.8, .8),
      ankle: Vector3(.42, .09, .2),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: -65,
    mat: (-.6, .7),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(-.18)
        ..seat()
        ..backrest(body, .72)
        ..barbell(body.rightHand);
    },
  ),
  'Incline_Push-Up': Motion(
    start: Pose(
      hip: Vector2(-.12, .671),
      lean: 53.6,
      hand: Vector3(.36, .45, .26),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(-.011, .471),
      lean: 69,
      hand: Vector3(.36, .45, .26),
      elbow: Vector3(-1, .3, .8),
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
  'Decline_Push-Up': Motion(
    start: Pose(
      hip: Vector2(.044, .52),
      lean: 92,
      hand: Vector3(.52, .05, .28),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .55, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(.014, .33),
      lean: 105,
      hand: Vector3(.52, .05, .28),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .55, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-1.05, .85),
    matWidth: 1.1,
    gear: (stage, body) => stage.crossBench(-.86, .42),
  ),
  'Push-Up_Wide': Motion(
    start: Pose(
      hip: Vector2(.018, .381),
      lean: 75.5,
      hand: Vector3(.47, .05, .46),
      elbow: Vector3(-.5, .3, 1),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(.04, .22),
      lean: 86.6,
      hand: Vector3(.47, .05, .46),
      elbow: Vector3(-.5, .3, 1),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-.95, .9),
    matWidth: 1.1,
    gear: (stage, body) {},
  ),
};
