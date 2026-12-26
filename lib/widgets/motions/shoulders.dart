import 'package:vector_math/vector_math_64.dart';

import '../lifter_body.dart';
import '../lifter_motion.dart';
import '../lifter_stage.dart';
import 'gear.dart';

final shouldersMotions = {
  'Barbell_Shoulder_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -5,
      hand: Vector3(.13, 1.42, .27),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .14),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.03, 1.95, .27),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .14),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Side_Lateral_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 4,
      hand: Vector3(.08, .91, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 4,
      hand: Vector3(.12, 1.41, .72),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.11, 1.04, .57),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -65,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Face_Pull': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.5, 1.47, .07),
      elbow: Vector3(0, .1, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -4,
      hand: Vector3(.13, 1.58, .26),
      elbow: Vector3(0, .1, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 55,
    mat: (-.3, 1.05),
    gear: (stage, body) {
      final hand = body.rightHand;
      final knot = Vector3(hand.x + .16, (hand.y + 1.5) / 2, 0);
      stage.cable(.85, 1.55, [knot]);
      for (final arm in body.arms) {
        stage.rod(knot, arm.tip, radius: .012, tone: Tone.pad);
      }
    },
  ),
  'Dumbbell_Shoulder_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(-.02, 1.1, .42),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(-.04, 1.55, .24),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .6)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Arnold_Dumbbell_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.18, 1.12, .12),
      elbow: Vector3(.3, -1, .1),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(-.04, 1.55, .22),
      elbow: Vector3(.1, -1, .6),
      ankle: Vector3(.42, .09, .15),
    ),
    handVia: Vector3(.08, 1.27, .4),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .6)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Machine_Shoulder_Military_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.08, 1.12, .36),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.04, 1.54, .32),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.65, .7),
    matWidth: 1,
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .6)
        ..tower(-.5, 1.7);
      stage.rod(
        Vector3(-.45, 1.25, -.48),
        Vector3(-.45, 1.25, .48),
        radius: .025,
        tone: Tone.frame,
      );
      for (final arm in body.arms) {
        final side = arm.tip.z.sign;
        stage
          ..rod(
            Vector3(-.45, 1.25, .46 * side),
            Vector3(arm.tip.x, arm.tip.y, .46 * side),
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(
            arm.tip,
            Vector3(arm.tip.x, arm.tip.y, .46 * side),
            radius: .014,
          );
      }
    },
  ),
  'Cable_Seated_Lateral_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 3,
      hand: Vector3(.12, .5, .3),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 3,
      hand: Vector3(.1, 1.02, .71),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.42, .09, .15),
    ),
    handVia: Vector3(.12, .66, .57),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -60,
    mat: (-.3, .65),
    matWidth: 1.9,
    gear: (stage, body) {
      stage.seat();
      for (final arm in body.arms) {
        final side = arm.root.z.sign;
        stage
          ..box(
            Vector3(.14, .35, -.86 * side),
            Vector3(.12, .7, .08),
            Tone.frame,
            behind: stage.depthOf(Vector3(0, 0, -side)) < 0,
          )
          ..disc(
            Vector3(.14, .14, -.8 * side),
            .045,
            .03,
            axis: Vector3(1, 0, 0),
          )
          ..rod(Vector3(.14, .14, -.8 * side), arm.tip, radius: .006);
      }
    },
  ),
  'Front_Dumbbell_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .92, .2),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.55, 1.48, .17),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.47, 1.13, .19),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, .7),
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'Reverse_Flyes': Motion(
    start: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(.32, .45, .1),
      elbow: Vector3(-1, .3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(.32, 1, .7),
      elbow: Vector3(-1, .3, 0),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.33, .62, .54),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.4, .6),
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Reverse_Machine_Flyes': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 5,
      hand: Vector3(.58, 1.07, .12),
      elbow: Vector3(0, -1, .2),
      ankle: Vector3(.3, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 5,
      hand: Vector3(.1, 1.07, .72),
      elbow: Vector3(0, -1, .2),
      ankle: Vector3(.3, .09, .2),
    ),
    handVia: Vector3(.47, 1.07, .52),
    out: 'Open up',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 125,
    mat: (-.35, 1),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..seat()
        ..tower(.8, 1.7)
        ..box(
          Vector3(.23, .88, 0),
          Vector3(.07, .42, .24),
          Tone.pad,
          depth: stage.depthOf(body.front) < 0
              ? null
              : stage.depthOf(body.at(.2, 0, 0)) + .12,
          behind: true,
        );
      for (final arm in body.arms) {
        final hand = arm.tip;
        final top = Vector3(hand.x, 1.6, hand.z);
        stage
          ..rod(
            Vector3(.7, 1.62, .12 * hand.z.sign),
            top,
            radius: .02,
            tone: Tone.frame,
          )
          ..rod(top, hand - Vector3(0, .1, 0), radius: .018, tone: Tone.frame);
      }
    },
  ),
  'Seated_Barbell_Military_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.13, 1.06, .28),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(-.02, 1.52, .28),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .6)
        ..barbell(body.rightHand);
    },
  ),
  'Standing_Dumbbell_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.03, 1.5, .42),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .24),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'Smith_Machine_Overhead_Shoulder_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.1, 1.1, .3),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -8,
      hand: Vector3(.1, 1.49, .3),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.45, .7),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(.1)
        ..seat()
        ..backrest(body, .6)
        ..barbell(body.rightHand);
    },
  ),
  'Upright_Barbell_Row': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.13, .92, .15),
      elbow: Vector3(-.2, .3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.33, .15),
      elbow: Vector3(-.1, .7, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Front_Plate_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, .92, .17),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.53, 1.42, .17),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.45, 1.14, .17),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, .7),
    gear: (stage, body) =>
        stage.disc(body.hands, .17, .04, axis: Vector3(1, 0, 0)),
  ),
  'Cable_Rear_Delt_Fly': Motion(
    start: Pose(
      hip: Vector2(-.05, .94),
      lean: 0,
      hand: Vector3(.45, 1.42, .02),
      elbow: Vector3(0, -.6, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.05, .94),
      lean: 0,
      hand: Vector3(.05, 1.42, .72),
      elbow: Vector3(0, -.6, 1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.36, 1.42, .5),
    out: 'Open up',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 125,
    mat: (-.4, .65),
    matWidth: 2.3,
    gear: (stage, body) => stage.towers(body, 1.6, x: .45, crossed: true),
  ),
  'Front_Cable_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(.1, .92, .26),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.02, .92, -.26), elbow: Vector3(-1, 0, -.3)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(.55, 1.42, .2),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.02, .92, -.26), elbow: Vector3(-1, 0, -.3)),
    ),
    handVia: Vector3(.46, 1.13, .23),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.85, .6),
    gear: (stage, body) => stage.cable(-.6, .15, [body.rightHand], tall: 1.6),
  ),
  'Seated_Side_Lateral_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 3,
      hand: Vector3(.06, .5, .3),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.42, .09, .15),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 3,
      hand: Vector3(.1, 1.02, .71),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.42, .09, .15),
    ),
    handVia: Vector3(.1, .66, .57),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -60,
    mat: (-.3, .65),
    matWidth: 1.1,
    gear: (stage, body) {
      stage
        ..seat()
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Band_Pull_Apart': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.52, 1.4, .13),
      elbow: Vector3(0, -.5, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.17, 1.4, .68),
      elbow: Vector3(0, -.5, 1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.43, 1.4, .48),
    out: 'Pull apart',
    back: 'Let go slowly',
    liftsFirst: true,
    mat: (-.4, .65),
    matWidth: 1,
    gear: (stage, body) =>
        stage.rod(body.arms.first.tip, body.arms.last.tip, tone: Tone.pad),
  ),
};
