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
  'Alternating_Floor_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(0, .64, .19),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
      left: Side(hand: Vector3(.08, .35, -.42)),
    ),
    end: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(.08, .35, .42),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
      left: Side(hand: Vector3(0, .64, -.19)),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: 60,
    mat: (-.45, 1.05),
    matWidth: 1.1,
    gear: (stage, body) => stage.kettlebells(body, way: Vector3(0, -.6, .8)),
  ),
  'One-Arm_Kettlebell_Floor_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(.08, .35, .42),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
      left: Side(hand: Vector3(.25, .05, -.62), elbow: Vector3(0, 0, -1)),
    ),
    end: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(0, .64, .19),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.88, .09, .13),
      knee: Vector3(0, 1, .1),
      left: Side(hand: Vector3(.25, .05, -.62), elbow: Vector3(0, 0, -1)),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    yaw: 60,
    mat: (-.45, 1.05),
    matWidth: 1.3,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(0, -.6, .8)),
  ),
  'Extended_Range_One-Arm_Kettlebell_Floor_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(.08, .35, .42),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.8, .11, -.22),
      knee: Vector3(0, 1, -.6),
      left: Side(
        hand: Vector3(.25, .05, -.62),
        elbow: Vector3(0, 0, -1),
        ankle: Vector3(1.3, .09, -.1),
        knee: Vector3(0, 1, -.1),
        toes: 70,
      ),
    ),
    end: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(0, .64, .12),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(.8, .11, -.22),
      knee: Vector3(0, 1, -.6),
      left: Side(
        hand: Vector3(.25, .05, -.62),
        elbow: Vector3(0, 0, -1),
        ankle: Vector3(1.3, .09, -.1),
        knee: Vector3(0, 1, -.1),
        toes: 70,
      ),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    yaw: 60,
    mat: (-.45, 1.45),
    matWidth: 1.3,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(0, -.6, .8)),
  ),
  'Leg-Over_Floor_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(.08, .35, .42),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(1.22, .24, -.18),
      knee: Vector3(0, 1, .1),
      toes: 70,
      left: Side(
        hand: Vector3(.25, .05, -.62),
        elbow: Vector3(0, 0, -1),
        ankle: Vector3(1.31, .09, -.08),
        toes: 70,
      ),
    ),
    end: Pose(
      hip: Vector2(.47, .11),
      lean: -90,
      hand: Vector3(0, .64, .19),
      elbow: Vector3(.3, -1, .8),
      ankle: Vector3(1.22, .24, -.18),
      knee: Vector3(0, 1, .1),
      toes: 70,
      left: Side(
        hand: Vector3(.25, .05, -.62),
        elbow: Vector3(0, 0, -1),
        ankle: Vector3(1.31, .09, -.08),
        toes: 70,
      ),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    yaw: 60,
    mat: (-.45, 1.45),
    matWidth: 1.3,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(0, -.6, .8)),
  ),
  'Around_The_Worlds': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.47, .6, .33),
      elbow: Vector3(0, -1, .3),
      ankle: Vector3(.86, .09, .19),
    ),
    steps: [
      Pose(
        hip: Vector2(.47, .56),
        lean: -90,
        hand: Vector3(.02, .64, .69),
        elbow: Vector3(0, -1, .3),
        ankle: Vector3(.86, .09, .19),
      ),
    ],
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.48, .62, .22),
      elbow: Vector3(0, -1, .3),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Sweep up',
    back: 'Sweep back',
    yaw: 45,
    mat: (-.6, .98),
    matWidth: 1.3,
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Barbell_Guillotine_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.05, 1.06, .4),
      elbow: Vector3(.1, -.8, 1),
      ankle: Vector3(.86, .09, .19),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.09, .73, .44),
      elbow: Vector3(.1, -.8, 1),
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
  'Bench_Press_-_With_Bands': Motion(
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
        ..ties(body.rightHand)
        ..barbell(body.rightHand);
    },
  ),
  'Chain_Press': Motion(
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
    matWidth: 1.2,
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
            Vector3(hand.x, 0, hand.z + .14 * hand.z.sign),
            radius: .025,
          );
      }
    },
  ),
  'One_Arm_Dumbbell_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.1, .22),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
      left: Side(hand: Vector3(.42, .68, -.2), elbow: Vector3(0, -.4, -1)),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.1, .77, .4),
      elbow: Vector3(.45, -.8, .75),
      ankle: Vector3(.86, .09, .19),
      left: Side(hand: Vector3(.42, .68, -.2), elbow: Vector3(0, -.4, -1)),
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 60,
    mat: (-.32, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(0, 0, 1), false);
    },
  ),
  'One-Arm_Flat_Bench_Dumbbell_Flye': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.1, .1),
      elbow: Vector3(.2, -1, .4),
      ankle: Vector3(.86, .09, .19),
      left: Side(hand: Vector3(.42, .68, -.2), elbow: Vector3(0, -.4, -1)),
    ),
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.02, .66, .65),
      elbow: Vector3(.2, -1, .4),
      ankle: Vector3(.86, .09, .19),
      left: Side(hand: Vector3(.42, .68, -.2), elbow: Vector3(0, -.4, -1)),
    ),
    handVia: Vector3(.01, .96, .47),
    out: 'Open up',
    back: 'Squeeze',
    yaw: 60,
    mat: (-.32, .98),
    matWidth: 1,
    gear: (stage, body) {
      stage
        ..flatBench()
        ..dumbbells(body, Vector3(1, 0, 0), false);
    },
  ),
  'Bent-Arm_Dumbbell_Pullover': Motion(
    start: Pose(
      hip: Vector2(.42, .4),
      lean: -70,
      hand: Vector3(.02, 1, .05),
      elbow: Vector3(.4, .2, 1),
      ankle: Vector3(.85, .09, .15),
    ),
    end: Pose(
      hip: Vector2(.42, .4),
      lean: -70,
      hand: Vector3(-.42, .64, .05),
      elbow: Vector3(.4, .2, 1),
      ankle: Vector3(.85, .09, .15),
    ),
    handVia: Vector3(-.28, .93, .05),
    out: 'Lower',
    back: 'Pull over',
    yaw: 35,
    mat: (-.7, 1.05),
    matWidth: 1.1,
    gear: (stage, body) {
      final along = (body.hands - body.at(0, 0, 0)).normalized();
      stage
        ..crossBench(0, .42)
        ..dumbbell(body.hands + along * .06, along);
    },
  ),
  'Front_Raise_And_Pullover': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(.49, .74, .2),
      elbow: Vector3(0, .2, 1),
      ankle: Vector3(.86, .09, .19),
    ),
    steps: [
      Pose(
        hip: Vector2(.47, .56),
        lean: -90,
        hand: Vector3(.02, 1.09, .2),
        elbow: Vector3(0, .2, 1),
        ankle: Vector3(.86, .09, .19),
      ),
    ],
    end: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(-.48, .66, .2),
      elbow: Vector3(0, .2, 1),
      ankle: Vector3(.86, .09, .19),
    ),
    out: 'Swing over',
    back: 'Swing back',
    yaw: 35,
    mat: (-.7, .98),
    gear: (stage, body) {
      stage
        ..flatBench()
        ..barbell(body.rightHand, plate: .14);
    },
  ),
  'Svend_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.2, 1.27, .04),
      elbow: Vector3(0, -.3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.52, 1.27, .04),
      elbow: Vector3(0, -.3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Press',
    back: 'Let back',
    liftsFirst: true,
    yaw: -40,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.disc(body.hands + Vector3(.05, 0, .012 * side), .11, .02);
      }
    },
  ),
  'Isometric_Chest_Squeezes': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.3, 1.25, .05),
      elbow: Vector3(0, 0, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.3, 1.25, .025),
      elbow: Vector3(0, 0, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Squeeze',
    back: 'Relax',
    liftsFirst: true,
    yaw: -40,
    gear: (stage, body) {},
  ),
  'Flat_Bench_Cable_Flyes': Motion(
    start: Pose(
      hip: Vector2(.47, .56),
      lean: -90,
      hand: Vector3(0, 1.1, .06),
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
    matWidth: 2.3,
    gear: (stage, body) {
      stage
        ..flatBench()
        ..towers(body, .4);
    },
  ),
  'Incline_Cable_Flye': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.3, 1.34, .06),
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
    matWidth: 2.3,
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..towers(body, .15, x: -.25);
    },
  ),
  'Incline_Cable_Chest_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.14, .96, .4),
      elbow: Vector3(.35, -.8, .8),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.28, 1.33, .12),
      elbow: Vector3(.35, -.8, .8),
      ankle: Vector3(.42, .09, .2),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    yaw: -65,
    mat: (-.45, .7),
    matWidth: 2.3,
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..towers(body, .3, x: -.25);
    },
  ),
  'Cable_Chest_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.14, .95, .38),
      elbow: Vector3(-.6, -.4, .8),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.44, 1.02, .1),
      elbow: Vector3(-.6, -.4, .8),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Press',
    back: 'Let back',
    liftsFirst: true,
    yaw: -55,
    mat: (-.6, .7),
    matWidth: 2.3,
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..towers(body, .95, x: -.35);
    },
  ),
  'Cable_Iron_Cross': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.42, .73),
      elbow: Vector3(-1, 0, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.08, .92, .22),
      elbow: Vector3(-1, 0, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.03, 1.04, .57),
    out: 'Pull down',
    back: 'Let up',
    liftsFirst: true,
    yaw: -65,
    matWidth: 2.3,
    gear: (stage, body) => stage.towers(body, 1.95),
  ),
  'Single-Arm_Cable_Crossover': Motion(
    start: Pose(
      hip: Vector2(-.05, .94),
      lean: 12,
      hand: Vector3(.12, 1.5, .69),
      elbow: Vector3(-.6, -.6, .4),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0, 1.05, -.24), elbow: Vector3(-.3, 0, -1)),
    ),
    end: Pose(
      hip: Vector2(-.05, .94),
      lean: 12,
      hand: Vector3(.42, 1.05, .0),
      elbow: Vector3(-.6, -.6, .4),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0, 1.05, -.24), elbow: Vector3(-.3, 0, -1)),
    ),
    handVia: Vector3(.46, 1.28, .4),
    out: 'Squeeze',
    back: 'Open up',
    liftsFirst: true,
    yaw: -65,
    matWidth: 2.1,
    gear: (stage, body) {
      final pulley = Vector3(0, 1.95, .98);
      stage
        ..box(
          Vector3(0, 1.05, 1.05),
          Vector3(.14, 2.1, .1),
          Tone.frame,
          behind: stage.depthOf(Vector3(0, 0, 1)) < 0,
        )
        ..rod(pulley, body.rightHand, radius: .006)
        ..disc(pulley, .045, .03, axis: Vector3(1, 0, 0));
    },
  ),
  'Decline_Smith_Press': Motion(
    start: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(.04, .98, .36),
      elbow: Vector3(.4, -.8, .75),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    end: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(.04, .7, .36),
      elbow: Vector3(.4, -.8, .75),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 50,
    mat: (-.55, 1.2),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(.04)
        ..declineBench(body)
        ..barbell(body.rightHand);
    },
  ),
  'Wide-Grip_Decline_Barbell_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.02, .9, .52),
      elbow: Vector3(.4, -.8, .75),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    end: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(.1, .67, .52),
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
        ..barbell(body.rightHand, half: .96);
    },
  ),
  'Wide-Grip_Decline_Barbell_Pullover': Motion(
    start: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(0, .97, .34),
      elbow: Vector3(-.3, .3, 1),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    end: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.5, .48, .34),
      elbow: Vector3(-.3, .3, 1),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    handVia: Vector3(-.33, .84, .34),
    out: 'Lower',
    back: 'Pull over',
    yaw: 50,
    mat: (-.7, 1.2),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..declineBench(body)
        ..barbell(body.rightHand, half: .75, plate: .14);
    },
  ),
  'Decline_Dumbbell_Flyes': Motion(
    start: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(-.02, 1, .08),
      elbow: Vector3(.4, -1, .4),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    end: Pose(
      hip: Vector2(.42, .6),
      lean: -105,
      hand: Vector3(.04, .6, .65),
      elbow: Vector3(.4, -1, .4),
      ankle: Vector3(.98, .36, .12),
      knee: Vector3(0, 1, .2),
      toes: 30,
    ),
    handVia: Vector3(0, .88, .47),
    out: 'Open up',
    back: 'Squeeze',
    yaw: 50,
    mat: (-.55, 1.2),
    matWidth: 1,
    gear: (stage, body) {
      stage
        ..declineBench(body)
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Hammer_Grip_Incline_DB_Bench_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.3, 1.34, .2),
      elbow: Vector3(.6, -.8, .3),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.13, .98, .27),
      elbow: Vector3(.6, -.8, .3),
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
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Incline_Dumbbell_Flyes_-_With_A_Twist': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.3, 1.34, .13),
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
        ..dumbbells(body, Vector3(body.reach, 0, 1 - body.reach)..normalize());
    },
  ),
  'Leverage_Chest_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.13, .92, .3),
      elbow: Vector3(-.6, -.4, .8),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.46, .98, .22),
      elbow: Vector3(-.6, -.4, .8),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Press',
    back: 'Let back',
    liftsFirst: true,
    mat: (-.65, .7),
    matWidth: 1,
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
        final z = .42 * arm.tip.z.sign;
        stage
          ..rod(
            Vector3(-.4, 1.6, z),
            Vector3(arm.tip.x, arm.tip.y, z),
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(arm.tip, Vector3(arm.tip.x, arm.tip.y, z), radius: .014);
      }
      for (final side in [1.0, -1.0]) {
        stage.disc(Vector3(-.4, 1.6, .54 * side), .17, .05);
      }
    },
  ),
  'Leverage_Decline_Chest_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.12, .8, .32),
      elbow: Vector3(-.8, .2, .8),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.42, .73, .24),
      elbow: Vector3(-.8, .2, .8),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Press',
    back: 'Let back',
    liftsFirst: true,
    mat: (-.65, .7),
    matWidth: 1,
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
        final z = .42 * arm.tip.z.sign;
        stage
          ..rod(
            Vector3(-.4, 1.6, z),
            Vector3(arm.tip.x, arm.tip.y, z),
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(arm.tip, Vector3(arm.tip.x, arm.tip.y, z), radius: .014);
      }
      for (final side in [1.0, -1.0]) {
        stage.disc(Vector3(-.4, 1.6, .54 * side), .17, .05);
      }
    },
  ),
  'Leverage_Incline_Chest_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -30,
      hand: Vector3(.0, 1, .32),
      elbow: Vector3(.1, -1, .7),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -30,
      hand: Vector3(.12, 1.33, .24),
      elbow: Vector3(.1, -1, .7),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Press',
    back: 'Let back',
    liftsFirst: true,
    mat: (-.8, .7),
    matWidth: 1,
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..tower(-.62, 1.5);
      stage.rod(
        Vector3(-.55, 1.2, -.46),
        Vector3(-.55, 1.2, .46),
        radius: .025,
        tone: Tone.frame,
      );
      for (final arm in body.arms) {
        final z = .42 * arm.tip.z.sign;
        stage
          ..rod(
            Vector3(-.55, 1.2, z),
            Vector3(arm.tip.x, arm.tip.y, z),
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(arm.tip, Vector3(arm.tip.x, arm.tip.y, z), radius: .014);
      }
      for (final side in [1.0, -1.0]) {
        stage.disc(Vector3(-.55, 1.2, .54 * side), .17, .05);
      }
    },
  ),
  'Plyo_Push-up': Motion(
    start: Pose(
      hip: Vector2(.04, .22),
      lean: 86.6,
      hand: Vector3(.48, .05, .28),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    steps: [
      Pose(
        hip: Vector2(0, .44),
        lean: 71.4,
        hand: Vector3(.48, .05, .28),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .17, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .5),
      lean: 66,
      hand: Vector3(.47, .13, .28),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Push off',
    back: 'Land',
    liftsFirst: true,
    yaw: -35,
    mat: (-.95, .9),
    gear: (stage, body) {},
  ),
  'Clock_Push-Up': Motion(
    start: Pose(
      hip: Vector2(.04, .22),
      lean: 86.6,
      hand: Vector3(.48, .05, .28),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    steps: [
      Pose(
        hip: Vector2(0, .44),
        lean: 71.4,
        hand: Vector3(.48, .05, .28),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .17, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .5),
      lean: 66,
      hand: Vector3(.44, .13, .46),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      aside: 0.05,
    ),
    out: 'Push off and turn',
    back: 'Land',
    liftsFirst: true,
    yaw: -35,
    mat: (-.95, .9),
    matWidth: 1.1,
    gear: (stage, body) {},
  ),
  'Pushups_Close_and_Wide_Hand_Positions': Motion(
    start: Pose(
      hip: Vector2(0, .44),
      lean: 71.4,
      hand: Vector3(.48, .05, .1),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    steps: [
      Pose(
        hip: Vector2(.04, .24),
        lean: 85.5,
        hand: Vector3(.47, .05, .14),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .17, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
      ),
      Pose(
        hip: Vector2(0, .44),
        lean: 71.4,
        hand: Vector3(.48, .13, .24),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .17, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
      ),
      Pose(
        hip: Vector2(.04, .24),
        lean: 85.5,
        hand: Vector3(.47, .05, .42),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .17, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
      ),
    ],
    end: Pose(
      hip: Vector2(.018, .381),
      lean: 75.5,
      hand: Vector3(.47, .05, .46),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Close, then wide',
    back: 'Wide, then close',
    yaw: -35,
    mat: (-.95, .9),
    matWidth: 1.1,
    gear: (stage, body) {},
  ),
  'Isometric_Wipers': Motion(
    start: Pose(
      hip: Vector2(.03, .3),
      lean: 81,
      hand: Vector3(.47, .05, .34),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      aside: 0.16,
    ),
    end: Pose(
      hip: Vector2(.03, .3),
      lean: 81,
      hand: Vector3(.47, .05, .34),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      aside: -0.16,
    ),
    out: 'Shift left',
    back: 'Shift right',
    yaw: -65,
    mat: (-.95, .9),
    matWidth: 1.1,
    gear: (stage, body) {},
  ),
  'Single-Arm_Push-Up': Motion(
    start: Pose(
      hip: Vector2(0, .44),
      lean: 71.4,
      hand: Vector3(.48, .05, .12),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.78, .17, .26),
      knee: Vector3(0, -1, .1),
      toes: -75,
      left: Side(hand: Vector3(-.02, .52, -.18), elbow: Vector3(-.3, .5, -1)),
    ),
    end: Pose(
      hip: Vector2(.04, .25),
      lean: 85,
      hand: Vector3(.48, .05, .12),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.78, .17, .26),
      knee: Vector3(0, -1, .1),
      toes: -75,
      left: Side(hand: Vector3(-.02, .33, -.18), elbow: Vector3(-.3, .5, -1)),
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-.95, .9),
    matWidth: 0.8,
    gear: (stage, body) {},
  ),
  'Incline_Push-Up_Reverse_Grip': Motion(
    start: Pose(
      hip: Vector2(-.12, .671),
      lean: 53.6,
      hand: Vector3(.34, .45, .2),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(-.011, .471),
      lean: 69,
      hand: Vector3(.34, .45, .2),
      elbow: Vector3(-1, 0, .3),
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
  'Incline_Push-Up_Wide': Motion(
    start: Pose(
      hip: Vector2(-.1, .62),
      lean: 57,
      hand: Vector3(.36, .45, .44),
      elbow: Vector3(-.5, .3, 1),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(-.011, .471),
      lean: 69,
      hand: Vector3(.36, .45, .44),
      elbow: Vector3(-.5, .3, 1),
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
  'Push-Ups_With_Feet_On_An_Exercise_Ball': Motion(
    start: Pose(
      hip: Vector2(.04, .55),
      lean: 94,
      hand: Vector3(.52, .05, .28),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .63, .08),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(.014, .36),
      lean: 107,
      hand: Vector3(.52, .05, .28),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .63, .08),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-1.1, .85),
    gear: (stage, body) => stage.ball(Vector3(-.76, .28, 0), .28, Tone.frame),
  ),
  'Incline_Push-Up_Depth_Jump': Motion(
    start: Pose(
      hip: Vector2(.03, .5),
      lean: 86,
      hand: Vector3(.5, .05, .2),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .42, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    steps: [
      Pose(
        hip: Vector2(.0, .3),
        lean: 97,
        hand: Vector3(.5, .05, .2),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .42, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
      ),
      Pose(
        hip: Vector2(.03, .58),
        lean: 81,
        hand: Vector3(.5, .24, .3),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .42, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
      ),
    ],
    end: Pose(
      hip: Vector2(.02, .56),
      lean: 83,
      hand: Vector3(.5, .17, .46),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .42, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Push off the floor',
    back: 'Drop back',
    liftsFirst: true,
    yaw: -35,
    mat: (-1.1, .85),
    matWidth: 1.3,
    gear: (stage, body) {
      stage.block(-.86, .3);
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.48, .06, .48 * side),
          Vector3(.3, .12, .24),
          Tone.frame,
          behind: false,
        );
      }
    },
  ),
  'Drop_Push': Motion(
    start: Pose(
      hip: Vector2(-.02, .5),
      lean: 67,
      hand: Vector3(.45, .17, .46),
      elbow: Vector3(-.7, .3, 1),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    steps: [
      Pose(
        hip: Vector2(-.01, .47),
        lean: 69,
        hand: Vector3(.47, .2, .3),
        elbow: Vector3(-.7, .3, 1),
        ankle: Vector3(-.8, .17, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
      ),
    ],
    end: Pose(
      hip: Vector2(.04, .27),
      lean: 84,
      hand: Vector3(.47, .05, .24),
      elbow: Vector3(-.7, .3, 1),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Drop between the boxes',
    back: 'Push back up',
    yaw: -35,
    mat: (-.95, .9),
    matWidth: 1.3,
    gear: (stage, body) {
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(.48, .06, .48 * side),
          Vector3(.3, .12, .24),
          Tone.frame,
          behind: false,
        );
      }
    },
  ),
  'Plyo_Kettlebell_Pushups': Motion(
    start: Pose(
      hip: Vector2(0, .44),
      lean: 71.4,
      hand: Vector3(.48, .28, .06),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      aside: -0.12,
      left: Side(hand: Vector3(.48, .05, -.42), elbow: Vector3(-1, .3, -.8)),
    ),
    steps: [
      Pose(
        hip: Vector2(.03, .34),
        lean: 79,
        hand: Vector3(.48, .28, .06),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .17, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
        aside: -0.1,
        left: Side(hand: Vector3(.48, .05, -.42), elbow: Vector3(-1, .3, -.8)),
      ),
      Pose(
        hip: Vector2(0, .5),
        lean: 66,
        hand: Vector3(.48, .3, .16),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .17, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
        aside: 0,
        left: Side(hand: Vector3(.48, .3, -.16), elbow: Vector3(-1, .3, -.8)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .44),
      lean: 71.4,
      hand: Vector3(.48, .05, .42),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      aside: 0.12,
      left: Side(hand: Vector3(.48, .28, -.06), elbow: Vector3(-1, .3, -.8)),
    ),
    out: 'Push to the other side',
    back: 'Push back',
    yaw: -60,
    mat: (-.95, .9),
    matWidth: 1.1,
    gear: (stage, body) => stage.kettlebell(Vector3(.48, .23, 0)),
  ),
  'Push_Up_to_Side_Plank': Motion(
    start: Pose(
      hip: Vector2(.04, .22),
      lean: 86.6,
      hand: Vector3(.48, .05, .28),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      roll: 0,
      left: Side(
        hand: Vector3(.48, .05, -.28),
        ankle: Vector3(-.8, .17, -.1),
        knee: Vector3(0, -1, -.1),
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .44),
        lean: 71.4,
        hand: Vector3(.48, .05, .28),
        elbow: Vector3(-1, .3, .8),
        ankle: Vector3(-.8, .17, .1),
        knee: Vector3(0, -1, .1),
        toes: -75,
        roll: 0,
        left: Side(
          hand: Vector3(.48, .05, -.28),
          ankle: Vector3(-.8, .17, -.1),
          knee: Vector3(0, -1, -.1),
        ),
      ),
      Pose(
        hip: Vector2(0, .46),
        lean: 70,
        hand: Vector3(.58, .74, .3),
        elbow: Vector3(-1, .2, .3),
        ankle: Vector3(-.8, .22, .07),
        knee: Vector3(0, -.7, .6),
        toes: -75,
        roll: 42,
        left: Side(
          hand: Vector3(.46, .05, -.13),
          ankle: Vector3(-.8, .13, -.05),
          knee: Vector3(0, -.7, .4),
          elbow: Vector3(-1, .2, -.8),
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .47),
      lean: 69,
      hand: Vector3(.46, 1.32, .02),
      elbow: Vector3(-1, 0, -.3),
      ankle: Vector3(-.8, .3, .02),
      knee: Vector3(0, -.2, 1),
      toes: -75,
      roll: 88,
      left: Side(
        hand: Vector3(.44, .05, 0),
        ankle: Vector3(-.8, .1, 0),
        knee: Vector3(0, -.2, 1),
        elbow: Vector3(-1, .2, -.3),
      ),
    ),
    out: 'Push up and turn',
    back: 'Turn back and lower',
    liftsFirst: true,
    yaw: -20,
    mat: (-.95, .95),
    matWidth: 0.9,
    gear: (stage, body) {},
  ),
  'Bodyweight_Flyes': Motion(
    start: Pose(
      hip: Vector2(-.01, .47),
      lean: 69,
      hand: Vector3(.46, .13, .2),
      elbow: Vector3(-.4, .3, 1),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(.03, .33),
      lean: 79,
      hand: Vector3(.46, .13, .52),
      elbow: Vector3(-.4, .3, 1),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Roll out',
    back: 'Pull together',
    yaw: -35,
    mat: (-.95, 1),
    matWidth: 1.5,
    gear: (stage, body) {
      for (final arm in body.arms) {
        final hand = Vector3(arm.tip.x, .11, arm.tip.z);
        stage.rod(hand - Vector3(.42, 0, 0), hand + Vector3(.42, 0, 0));
        for (final end in [-.36, .36]) {
          stage.disc(
            hand + Vector3(end, 0, 0),
            .11,
            .05,
            axis: Vector3(1, 0, 0),
          );
        }
      }
    },
  ),
  'Suspended_Push-Up': Motion(
    start: Pose(
      hip: Vector2(-.08, .6),
      lean: 59,
      hand: Vector3(.42, .34, .26),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(.02, .4),
      lean: 74,
      hand: Vector3(.44, .34, .34),
      elbow: Vector3(-1, .3, .8),
      ankle: Vector3(-.8, .17, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: -35,
    mat: (-.95, .85),
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage
          ..rod(
            Vector3(.45, 1.9, .2 * arm.tip.z.sign),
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
        Vector3(.45, 1.9, -.45),
        Vector3(.45, 1.9, .45),
        radius: .025,
        tone: Tone.frame,
      );
    },
  ),
  'Chest_Push_multiple_response': Motion(
    start: Pose(
      hip: Vector2(-.22, .5),
      lean: 10,
      hand: Vector3(.1, .8, .11),
      elbow: Vector3(-.8, -.5, .6),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.6, .1),
      toes: 180,
    ),
    steps: [
      Pose(
        hip: Vector2(-.1, .52),
        lean: 8,
        hand: Vector3(.18, .86, .11),
        elbow: Vector3(-.8, -.5, .6),
        ankle: Vector3(-.52, .1, .1),
        knee: Vector3(1, -.6, .1),
        toes: 180,
      ),
    ],
    end: Pose(
      hip: Vector2(-.02, .53),
      lean: 22,
      hand: Vector3(.66, 1.08, .11),
      elbow: Vector3(-.8, -.5, .6),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.6, .1),
      toes: 180,
    ),
    out: 'Throw',
    back: 'Catch',
    liftsFirst: true,
    yaw: -35,
    mat: (-.75, 1.6),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(
            .08 + (body.reach > .75 ? (body.reach - .75) * 3 : 0.0),
            0,
            0,
          ),
      .13,
    ),
  ),
  'Chest_Push_single_response': Motion(
    start: Pose(
      hip: Vector2(-.1, .52),
      lean: 2,
      hand: Vector3(.13, .86, .11),
      elbow: Vector3(-.8, -.5, .6),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.6, .1),
      toes: 180,
    ),
    steps: [
      Pose(
        hip: Vector2(-.03, .53),
        lean: 16,
        hand: Vector3(.5, 1, .11),
        elbow: Vector3(-.8, -.5, .6),
        ankle: Vector3(-.52, .1, .1),
        knee: Vector3(1, -.6, .1),
        toes: 180,
      ),
    ],
    end: Pose(
      hip: Vector2(.04, .5),
      lean: 48,
      hand: Vector3(.88, .72, .11),
      elbow: Vector3(-.8, -.5, .6),
      ankle: Vector3(-.52, .1, .1),
      knee: Vector3(1, -.6, .1),
      toes: 180,
    ),
    out: 'Throw and fall forward',
    back: 'Come back up',
    liftsFirst: true,
    yaw: -35,
    mat: (-.75, 1.7),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(
            .08 + (body.reach > .75 ? (body.reach - .75) * 3 : 0.0),
            0,
            0,
          ),
      .13,
    ),
  ),
  'Chest_Push_from_3_point_stance': Motion(
    start: Pose(
      hip: Vector2(-.42, .62),
      lean: 78,
      hand: Vector3(.28, .2, .1),
      elbow: Vector3(-1, 0, .4),
      ankle: Vector3(-.35, .09, .12),
      left: Side(ankle: Vector3(-.8, .14, -.12), toes: -35),
    ),
    steps: [
      Pose(
        hip: Vector2(-.2, .78),
        lean: 45,
        hand: Vector3(.32, .88, .11),
        elbow: Vector3(-1, 0, .4),
        ankle: Vector3(0, .16, .12),
        left: Side(ankle: Vector3(-.62, .15, -.12), toes: -35),
      ),
    ],
    end: Pose(
      hip: Vector2(.12, .86),
      lean: 25,
      hand: Vector3(.85, 1.32, .1),
      elbow: Vector3(-1, 0, .4),
      ankle: Vector3(.5, .09, .12),
      left: Side(ankle: Vector3(-.42, .16, -.12), toes: -50),
    ),
    out: 'Step and throw',
    back: 'Step back',
    liftsFirst: true,
    yaw: -35,
    mat: (-1.1, 1.8),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(
            .08 + (body.reach > .75 ? (body.reach - .75) * 3 : 0.0),
            0,
            0,
          ),
      .13,
    ),
  ),
  'Chest_Push_with_Run_Release': Motion(
    start: Pose(
      hip: Vector2(-.45, .7),
      lean: 48,
      hand: Vector3(.1, .58, .11),
      elbow: Vector3(-1, 0, .4),
      ankle: Vector3(-.3, .09, .12),
      left: Side(ankle: Vector3(-.5, .09, -.12), toes: 0),
    ),
    steps: [
      Pose(
        hip: Vector2(-.15, .84),
        lean: 25,
        hand: Vector3(.25, 1.12, .11),
        elbow: Vector3(-1, 0, .4),
        ankle: Vector3(-.05, .09, .12),
        left: Side(ankle: Vector3(-.05, .3, -.12), toes: -20),
      ),
    ],
    end: Pose(
      hip: Vector2(.15, .88),
      lean: 20,
      hand: Vector3(.82, 1.36, .11),
      elbow: Vector3(-1, 0, .4),
      ankle: Vector3(-.3, .22, .12),
      toes: -55,
      left: Side(ankle: Vector3(.48, .09, -.12), toes: 0),
    ),
    out: 'Run and throw',
    back: 'Walk back',
    liftsFirst: true,
    yaw: -35,
    mat: (-1, 1.8),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(
            .08 + (body.reach > .75 ? (body.reach - .75) * 3 : 0.0),
            0,
            0,
          ),
      .13,
    ),
  ),
  'Medicine_Ball_Chest_Pass': Motion(
    start: Pose(
      hip: Vector2(-.03, .9),
      lean: 2,
      hand: Vector3(.18, 1.22, .11),
      elbow: Vector3(-.6, -.7, .6),
      ankle: Vector3(0, .09, .16),
    ),
    end: Pose(
      hip: Vector2(.05, .9),
      lean: 8,
      hand: Vector3(.64, 1.38, .11),
      elbow: Vector3(-.6, -.7, .6),
      ankle: Vector3(0, .09, .16),
    ),
    out: 'Throw',
    back: 'Catch',
    liftsFirst: true,
    yaw: -35,
    mat: (-.5, 1.6),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(
            .08 + (body.reach > .75 ? (body.reach - .75) * 4 : 0.0),
            0,
            0,
          ),
      .13,
    ),
  ),
  'Forward_Drag_with_Press': Motion(
    start: Pose(
      hip: Vector2(-.05, .84),
      lean: 32,
      hand: Vector3(.32, 1.12, .3),
      elbow: Vector3(-1, -.2, .5),
      ankle: Vector3(.3, .09, .12),
      left: Side(ankle: Vector3(-.4, .17, -.12), toes: -45),
    ),
    end: Pose(
      hip: Vector2(.05, .84),
      lean: 36,
      hand: Vector3(.8, 1.25, .2),
      elbow: Vector3(-1, -.2, .5),
      ankle: Vector3(.0, .09, .12),
      toes: -5,
      left: Side(ankle: Vector3(.38, .09, -.12), toes: 0),
    ),
    out: 'Step and press',
    back: 'Let back',
    liftsFirst: true,
    yaw: -30,
    mat: (-1.9, .85),
    matWidth: 0.9,
    gear: (stage, body) {
      stage.sled(-1.45);
      for (final arm in body.arms) {
        stage.rod(
          Vector3(-1.1, .12, .1 * arm.tip.z.sign),
          arm.tip,
          radius: .008,
        );
      }
    },
  ),
  'Heavy_Bag_Thrust': Motion(
    start: Pose(
      hip: Vector2(-.1, .88),
      lean: 8,
      hand: Vector3(.3, 1.25, .16),
      elbow: Vector3(-1, -.5, .5),
      ankle: Vector3(-.38, .13, .14),
      toes: -30,
      twist: 28,
      left: Side(
        hand: Vector3(.1, 1.2, -.2),
        elbow: Vector3(-1, -.6, -.3),
        ankle: Vector3(.22, .09, -.12),
        toes: 0,
      ),
    ),
    end: Pose(
      hip: Vector2(0, .87),
      lean: 14,
      hand: Vector3(.72, 1.3, .1),
      elbow: Vector3(-1, -.5, .5),
      ankle: Vector3(-.38, .13, .14),
      toes: -30,
      twist: -22,
      left: Side(
        hand: Vector3(.1, 1.2, -.2),
        elbow: Vector3(-1, -.6, -.3),
        ankle: Vector3(.22, .09, -.12),
        toes: 0,
      ),
    ),
    out: 'Push hard',
    back: 'Catch it',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, 1.1),
    matWidth: 0.9,
    gear: (stage, body) {
      final x = .5 + .42 * body.reach;
      final top = Vector3(.5, 2.4, 0);
      final low = Vector3(x, .85 + .06 * body.reach, 0);
      final high = top + (low - top) * .42;
      stage
        ..rod(top, high)
        ..toned([(high + (low - high) * .1, .17), (low, .17)], Tone.pad);
    },
  ),
};
