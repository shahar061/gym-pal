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
        ..box(Vector3(-.1, .15, 0), Vector3(.08, .3, .26), Tone.frame)
        ..box(Vector3(.55, .24, 0), Vector3(.08, .48, .2), Tone.frame)
        ..box(Vector3(.62, .53, 0), Vector3(.36, .07, .26), Tone.pad, angle: 15)
        ..backrest(body, .84)
        ..rod(
          Vector3(.86, .5, -.24),
          Vector3(.86, .5, .24),
          radius: .05,
          tone: Tone.pad,
        )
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
    gear: (stage, body) {
      for (final arm in body.arms) {
        final side = arm.root.z.sign;
        stage
          ..box(
            Vector3(0, 1.05, 1.05 * side),
            Vector3(.14, 2.1, .1),
            Tone.frame,
            behind: stage.depthOf(Vector3(0, 0, side)) < 0,
          )
          ..rod(Vector3(0, 1.95, .98 * side), arm.tip, radius: .006)
          ..disc(
            Vector3(0, 1.95, .98 * side),
            .045,
            .03,
            axis: Vector3(1, 0, 0),
          );
      }
    },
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
};
