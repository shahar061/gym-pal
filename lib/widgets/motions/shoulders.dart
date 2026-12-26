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
  'Alternating_Cable_Shoulder_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.03, 1.5, .42),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0, 1.93, -0.24)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .24),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.03, 1.5, -0.42)),
    ),
    out: 'Switch',
    back: 'Switch',
    matWidth: 2.3,
    gear: (stage, body) => stage.towers(body, .3),
  ),
  'Cable_Shoulder_Press': Motion(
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
    matWidth: 2.3,
    gear: (stage, body) => stage.towers(body, .3),
  ),
  'Seated_Cable_Shoulder_Press': Motion(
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
    matWidth: 2.3,
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .6)
        ..towers(body, .3);
    },
  ),
  'Alternating_Kettlebell_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.13, 1.41, .2),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0, 1.93, -0.22)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.13, 1.41, -0.2)),
    ),
    out: 'Switch',
    back: 'Switch',
    gear: (stage, body) => stage.kettlebells(body, way: Vector3(-.3, -.5, .8)),
  ),
  'Two-Arm_Kettlebell_Military_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.13, 1.41, .2),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.kettlebells(body, way: Vector3(-.3, -.5, .8)),
  ),
  'Kettlebell_Arnold_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    handVia: Vector3(.08, 1.62, .42),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(-.3, -.5, .8)),
  ),
  'Kettlebell_Seated_Press': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(.12, 1.03, .24),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
      left: Side(hand: Vector3(.2, .62, -.3), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(0, 1.52, .22),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
      left: Side(hand: Vector3(.2, .62, -.3), elbow: Vector3(-1, 0, -.6)),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..kettlebells(body, left: false, way: Vector3(-.3, -.5, .8));
    },
  ),
  'One-Arm_Kettlebell_Military_Press_To_The_Side': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      tilt: 0,
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.02, 1.9, .3),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      tilt: -16,
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(-.3, -.5, .8)),
  ),
  'One-Arm_Kettlebell_Para_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.03, 1.45, .42),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(-.3, -.5, .8)),
  ),
  'Dumbbell_One-Arm_Shoulder_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.03, 1.5, .42),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .24),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1), false),
  ),
  'Standing_Palm-In_One-Arm_Dumbbell_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.12, 1.46, .24),
      elbow: Vector3(.6, -1, .2),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.6, -1, .2),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0), false),
  ),
  'Standing_Palms-In_Dumbbell_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.12, 1.46, .24),
      elbow: Vector3(.6, -1, .2),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.6, -1, .2),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Standing_Alternating_Dumbbell_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.03, 1.5, .42),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0, 1.93, -0.24)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.93, .24),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.03, 1.5, -0.42)),
    ),
    out: 'Switch',
    back: 'Switch',
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'See-Saw_Press_Alternating_Side_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.08, 1.45, .32),
      elbow: Vector3(.4, -1, .3),
      ankle: Vector3(0, .09, .12),
      tilt: 10,
      left: Side(hand: Vector3(0, 1.9, -0.3)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.9, .3),
      elbow: Vector3(.4, -1, .3),
      ankle: Vector3(0, .09, .12),
      tilt: -10,
      left: Side(hand: Vector3(0.08, 1.45, -0.32)),
    ),
    out: 'Switch',
    back: 'Switch',
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Standing_Barbell_Press_Behind_Neck': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(-.13, 1.47, .4),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      nod: 14,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(0, 1.88, .36),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      nod: 0,
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Standing_Bradford_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.15, 1.46, .33),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: -2,
        hand: Vector3(0, 1.87, .33),
        elbow: Vector3(.2, -1, .5),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(-.14, 1.48, .36),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(0, .09, .12),
      nod: 12,
    ),
    out: 'Over to the back',
    back: 'Over to the front',
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Bradford_Rocky_Presses': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(.15, 1.05, .33),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .53),
        lean: 0,
        hand: Vector3(0, 1.46, .33),
        elbow: Vector3(.2, -1, .5),
        ankle: Vector3(.42, .09, .15),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(-.14, 1.07, .36),
      elbow: Vector3(.2, -1, .5),
      ankle: Vector3(.42, .09, .15),
      nod: 12,
    ),
    out: 'Over to the back',
    back: 'Over to the front',
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..barbell(body.rightHand);
    },
  ),
  'Shoulder_Press_-_With_Bands': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.05, 1.48, .36),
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
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage.band(Vector3(.03, .02, .14 * arm.tip.z.sign), arm.tip);
      }
    },
  ),
  'Anti-Gravity_Press': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.34, .92, .27),
      elbow: Vector3(-.5, -.8, .7),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.6, 1.24, .27),
      elbow: Vector3(-.5, -.8, .7),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    out: 'Press',
    back: 'Let back',
    liftsFirst: true,
    yaw: 40,
    mat: (-.85, .9),
    gear: (stage, body) {
      stage
        ..chestPad(body)
        ..barbell(body.rightHand, half: .75, plate: .14);
    },
  ),
  'Handstand_Push-Ups': Motion(
    start: Pose(
      hip: Vector2(0, 1.1),
      lean: 180,
      hand: Vector3(-.06, .05, .3),
      elbow: Vector3(-1, 0, .6),
      ankle: Vector3(.06, 1.95, .1),
      knee: Vector3(-1, 0, .1),
      toes: 100,
    ),
    end: Pose(
      hip: Vector2(-.02, .88),
      lean: 180,
      hand: Vector3(-.06, .05, .3),
      elbow: Vector3(-1, 0, .6),
      ankle: Vector3(.06, 1.73, .1),
      knee: Vector3(-1, 0, .1),
      toes: 100,
    ),
    out: 'Lower',
    back: 'Push up',
    yaw: 130,
    mat: (-.6, .3),
    matWidth: 1,
    gear: (stage, body) => stage.box(
      Vector3(.2, 1.05, 0),
      Vector3(.08, 2.1, 1),
      Tone.frame,
      behind: stage.depthOf(Vector3(1, 0, 0)) < 0,
    ),
  ),
  'Push_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.42, .26),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(.14, 1.32, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.1, 1.58, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.92, .26),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Dip and drive',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Push_Press_-_Behind_the_Neck': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(-.1, 1.48, .38),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      nod: 10,
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(-.12, 1.38, .38),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        nod: 10,
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(-.06, 1.62, .37),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        nod: 10,
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.88, .36),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      nod: 0,
    ),
    out: 'Dip and drive',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Double_Kettlebell_Push_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(.12, 1.26, .15),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.1, 1.52, .18),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Dip and drive',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.kettlebells(body, way: Vector3(-.3, -.5, .8)),
  ),
  'One-Arm_Kettlebell_Push_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(.12, 1.26, .15),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.1, 1.52, .18),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Dip and drive',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(-.3, -.5, .8)),
  ),
  'Double_Kettlebell_Jerk': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(.12, 1.26, .15),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.1, 1.52, .18),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(-.05, .86),
        lean: 4,
        hand: Vector3(0, 1.83, .22),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Dip, drive and catch',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.kettlebells(body, way: Vector3(-.3, -.5, .8)),
  ),
  'One-Arm_Kettlebell_Jerk': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(.12, 1.26, .15),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.1, 1.52, .18),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
      ),
      Pose(
        hip: Vector2(-.05, .86),
        lean: 4,
        hand: Vector3(0, 1.83, .22),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Dip, drive and catch',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(-.3, -.5, .8)),
  ),
  'One-Arm_Kettlebell_Split_Jerk': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
      left: Side(
        hand: Vector3(.05, 1.12, -.6),
        elbow: Vector3(-1, 0, -.4),
        ankle: Vector3(0, .09, -.12),
        toes: 0,
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 2,
        hand: Vector3(.12, 1.26, .15),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(
          hand: Vector3(.05, 1.12, -.6),
          elbow: Vector3(-1, 0, -.4),
          ankle: Vector3(0, .09, -.12),
          toes: 0,
        ),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.1, 1.52, .18),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(
          hand: Vector3(.05, 1.12, -.6),
          elbow: Vector3(-1, 0, -.4),
          ankle: Vector3(0, .09, -.12),
          toes: 0,
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .78),
      lean: 0,
      hand: Vector3(0, 1.78, .22),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(.36, .09, .12),
      toes: 0,
      left: Side(
        hand: Vector3(.05, 1.12, -.6),
        elbow: Vector3(-1, 0, -.4),
        ankle: Vector3(-.42, .15, -.12),
        toes: -45,
      ),
    ),
    out: 'Dip, drive and split',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .65),
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(-.3, -.5, .8)),
  ),
  'Jerk_Balance': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 0,
      hand: Vector3(.14, 1.42, .26),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(.12, .09, .12),
      left: Side(ankle: Vector3(-.2, .11, -.12), toes: -15),
    ),
    steps: [
      Pose(
        hip: Vector2(-.02, .84),
        lean: 0,
        hand: Vector3(.14, 1.33, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(.12, .09, .12),
        left: Side(ankle: Vector3(-.2, .11, -.12), toes: -15),
      ),
      Pose(
        hip: Vector2(0, .92),
        lean: 0,
        hand: Vector3(.1, 1.52, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(.12, .09, .12),
        left: Side(ankle: Vector3(-.2, .11, -.12), toes: -15),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .78),
      lean: 0,
      hand: Vector3(0, 1.76, .27),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(.36, .09, .12),
      left: Side(ankle: Vector3(-.42, .15, -.12), toes: -45),
    ),
    out: 'Dip and step under',
    back: 'Step back',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .65),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Kettlebell_Thruster': Motion(
    start: Pose(
      hip: Vector2(-.25, .5),
      lean: 18,
      hand: Vector3(.1, .97, .15),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
    ),
    steps: [
      Pose(
        hip: Vector2(-.06, .84),
        lean: 6,
        hand: Vector3(.13, 1.3, .15),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .17),
        knee: Vector3(1, 0, .35),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
    ),
    out: 'Stand up and press',
    back: 'Lower and squat',
    liftsFirst: true,
    mat: (-.6, .5),
    gear: (stage, body) => stage.kettlebells(body, way: Vector3(-.3, -.5, .8)),
  ),
  'Clean_and_Press': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 36,
        hand: Vector3(.1, .6, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.16, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(-.05, .87),
        lean: 4,
        hand: Vector3(.24, 1.28, .27),
        elbow: Vector3(.1, -.5, 1),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.92, .26),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Clean, then press',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Clean_and_Jerk': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.09, .2, .26),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
    ),
    steps: [
      Pose(
        hip: Vector2(-.14, .78),
        lean: 36,
        hand: Vector3(.1, .6, .26),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.16, 1.08, .26),
        elbow: Vector3(-.3, .3, 1),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(-.05, .87),
        lean: 4,
        hand: Vector3(.24, 1.28, .27),
        elbow: Vector3(.1, -.5, 1),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
      Pose(
        hip: Vector2(0, .93),
        lean: 0,
        hand: Vector3(.14, 1.42, .26),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .12),
        toes: 0,
        left: Side(ankle: Vector3(0, .09, -.12), toes: 0),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .78),
      lean: 0,
      hand: Vector3(0, 1.76, .27),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(.36, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(-.42, .15, -.12), toes: -45),
    ),
    out: 'Clean, then jerk',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.7, .65),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Log_Lift': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.14, .22, .18),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(-.36, .55),
        lean: 42,
        hand: Vector3(.14, .66, .18),
        elbow: Vector3(-.8, .3, .8),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(-.05, .9),
        lean: -6,
        hand: Vector3(.2, 1.3, .18),
        elbow: Vector3(.4, -.6, .8),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.92, .18),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Clean, then press',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .6),
    matWidth: 1.3,
    gear: (stage, body) {
      final log = body.hands + Vector3(.02, 0, 0);
      stage.toned([
        for (final z in [-.55, .55]) (log + Vector3(0, 0, z), .12),
      ], Tone.steel);
    },
  ),
  'Circus_Bell': Motion(
    start: Pose(
      hip: Vector2(-.32, .52),
      lean: 62,
      hand: Vector3(.12, .22, .07),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.12, .22, -.05), elbow: Vector3(-1, 0, -.4)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.12, .8),
        lean: 30,
        hand: Vector3(.14, .7, .1),
        elbow: Vector3(-1, 0, .3),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(.14, .7, -.02), elbow: Vector3(-1, 0, -.4)),
      ),
      Pose(
        hip: Vector2(-.03, .92),
        lean: -3,
        hand: Vector3(.17, 1.4, .24),
        elbow: Vector3(.3, -.5, .9),
        ankle: Vector3(0, .09, .12),
        left: Side(
          hand: Vector3(.22, 1.25, -.02),
          elbow: Vector3(-.4, -.4, -.9),
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.9, .26),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .12),
      tilt: -6,
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Clean, then press',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .5),
    gear: (stage, body) {
      final hand = body.rightHand;
      stage.rod(
        hand - Vector3(0, 0, .16),
        hand + Vector3(0, 0, .16),
        radius: .026,
      );
      for (final side in [1.0, -1.0]) {
        stage.toned([
          (hand + Vector3(0, 0, .16 * side), .11),
          (hand + Vector3(0, 0, .2 * side), .11),
        ], Tone.plate);
      }
    },
  ),
  'Double_Kettlebell_Snatch': Motion(
    start: Pose(
      hip: Vector2(-.3, .76),
      lean: 58,
      hand: Vector3(-.02, .62, .1),
      elbow: Vector3(-.4, .1, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
    ),
    steps: [
      Pose(
        hip: Vector2(-.05, .9),
        lean: 10,
        hand: Vector3(.36, 1.02, .16),
        elbow: Vector3(-.4, .1, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.3, 1.5, .24),
        elbow: Vector3(-.2, .2, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.3, -.6, .8),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
    ),
    out: 'Swing overhead',
    back: 'Swing back down',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .6),
    gear: (stage, body) {
      final up = ((body.reach - .55) / .45).clamp(0.0, 1.0);
      for (final arm in body.arms) {
        stage.kettlebell(
          arm.tip,
          Vector3(-.3 * up, -1 + .5 * up, .8 * up * arm.root.z.sign)
            ..normalize(),
        );
      }
    },
  ),
  'One-Arm_Kettlebell_Snatch': Motion(
    start: Pose(
      hip: Vector2(-.3, .76),
      lean: 58,
      hand: Vector3(-.02, .62, .1),
      elbow: Vector3(-.4, .1, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(-.25, .8, -.35), elbow: Vector3(-1, .2, -.4)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.05, .9),
        lean: 10,
        hand: Vector3(.36, 1.02, .16),
        elbow: Vector3(-.4, .1, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
        left: Side(hand: Vector3(-.25, .8, -.35), elbow: Vector3(-1, .2, -.4)),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.3, 1.5, .24),
        elbow: Vector3(-.2, .2, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
        left: Side(hand: Vector3(-.25, .8, -.35), elbow: Vector3(-1, .2, -.4)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.3, -.6, .8),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Swing overhead',
    back: 'Swing back down',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .6),
    gear: (stage, body) {
      final up = ((body.reach - .55) / .45).clamp(0.0, 1.0);
      for (final arm in body.arms.take(1)) {
        stage.kettlebell(
          arm.tip,
          Vector3(-.3 * up, -1 + .5 * up, .8 * up * arm.root.z.sign)
            ..normalize(),
        );
      }
    },
  ),
  'One-Arm_Kettlebell_Split_Snatch': Motion(
    start: Pose(
      hip: Vector2(-.3, .76),
      lean: 58,
      hand: Vector3(-.02, .62, .1),
      elbow: Vector3(-.4, .1, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
      toes: 0,
      left: Side(
        hand: Vector3(-.25, .8, -.35),
        elbow: Vector3(-1, .2, -.4),
        ankle: Vector3(0, .09, -.2),
        toes: 0,
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(-.05, .9),
        lean: 10,
        hand: Vector3(.36, 1.02, .16),
        elbow: Vector3(-.4, .1, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
        toes: 0,
        left: Side(
          hand: Vector3(-.25, .8, -.35),
          elbow: Vector3(-1, .2, -.4),
          ankle: Vector3(0, .09, -.2),
          toes: 0,
        ),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.3, 1.5, .24),
        elbow: Vector3(-.2, .2, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
        toes: 0,
        left: Side(
          hand: Vector3(-.25, .8, -.35),
          elbow: Vector3(-1, .2, -.4),
          ankle: Vector3(0, .09, -.2),
          toes: 0,
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .78),
      lean: 0,
      hand: Vector3(0, 1.78, .22),
      elbow: Vector3(.3, -.6, .8),
      ankle: Vector3(.36, .09, .12),
      knee: Vector3(1, 0, .3),
      toes: 0,
      left: Side(
        hand: Vector3(.05, 1.12, -.6),
        elbow: Vector3(-1, 0, -.4),
        ankle: Vector3(-.42, .15, -.12),
        toes: -45,
      ),
    ),
    out: 'Swing up and split',
    back: 'Swing back down',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .65),
    gear: (stage, body) {
      final up = ((body.reach - .55) / .45).clamp(0.0, 1.0);
      for (final arm in body.arms.take(1)) {
        stage.kettlebell(
          arm.tip,
          Vector3(-.3 * up, -1 + .5 * up, .8 * up * arm.root.z.sign)
            ..normalize(),
        );
      }
    },
  ),
  'Two-Arm_Kettlebell_Clean': Motion(
    start: Pose(
      hip: Vector2(-.3, .76),
      lean: 58,
      hand: Vector3(-.02, .62, .1),
      elbow: Vector3(-.4, .1, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
    ),
    steps: [
      Pose(
        hip: Vector2(-.04, .92),
        lean: 6,
        hand: Vector3(.24, .98, .17),
        elbow: Vector3(-.7, -.3, .6),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.36, .15),
      elbow: Vector3(-.1, -1, .4),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
    ),
    out: 'Swing to the shoulders',
    back: 'Swing back down',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .5),
    gear: (stage, body) {
      final up = ((body.reach - .55) / .45).clamp(0.0, 1.0);
      for (final arm in body.arms) {
        stage.kettlebell(
          arm.tip,
          Vector3(-.3 * up, -1 + .5 * up, .8 * up * arm.root.z.sign)
            ..normalize(),
        );
      }
    },
  ),
  'One-Arm_Kettlebell_Clean_and_Jerk': Motion(
    start: Pose(
      hip: Vector2(-.3, .76),
      lean: 58,
      hand: Vector3(-.02, .62, .1),
      elbow: Vector3(-.4, .1, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(-.25, .8, -.35), elbow: Vector3(-1, .2, -.4)),
    ),
    steps: [
      Pose(
        hip: Vector2(-.04, .92),
        lean: 6,
        hand: Vector3(.24, .98, .17),
        elbow: Vector3(-.7, -.3, .6),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
        left: Side(hand: Vector3(-.25, .8, -.35), elbow: Vector3(-1, .2, -.4)),
      ),
      Pose(
        hip: Vector2(0, .93),
        lean: 0,
        hand: Vector3(.17, 1.33, .16),
        elbow: Vector3(-.1, -1, .4),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
        left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
      ),
      Pose(
        hip: Vector2(-.06, .86),
        lean: 2,
        hand: Vector3(.12, 1.32, .16),
        elbow: Vector3(.4, -1, .4),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
        left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.09, 1.55, .18),
        elbow: Vector3(.5, -1, .3),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
        left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.93, .22),
      elbow: Vector3(.5, -1, .3),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(.05, 1.12, -.6), elbow: Vector3(-1, 0, -.4)),
    ),
    out: 'Clean, then jerk',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .5),
    gear: (stage, body) {
      final up = ((body.reach - .55) / .45).clamp(0.0, 1.0);
      for (final arm in body.arms.take(1)) {
        stage.kettlebell(
          arm.tip,
          Vector3(-.3 * up, -1 + .5 * up, .8 * up * arm.root.z.sign)
            ..normalize(),
        );
      }
    },
  ),
  'Alternating_Deltoid_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .92, .2),
      elbow: Vector3(-.6, -.1, 1),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.47, 1.13, .19),
        elbow: Vector3(-.6, -.1, 1),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.55, 1.46, .18),
        elbow: Vector3(-.6, -.1, 1),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.47, 1.13, .19),
        elbow: Vector3(-.6, -.1, 1),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.12, .91, .26),
        elbow: Vector3(-.6, -.1, 1),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.13, 1.06, .59),
        elbow: Vector3(-.6, -.1, 1),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.1, 1.41, .72),
      elbow: Vector3(-.6, -.1, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Raise to the front, then the side',
    back: 'Then the other way',
    liftsFirst: true,
    yaw: -55,
    mat: (-.4, .7),
    matWidth: 0.9,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Side_Laterals_to_Front_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .92, .2),
      elbow: Vector3(-.5, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.47, 1.13, .19),
        elbow: Vector3(-.5, -.2, 1),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.54, 1.43, .22),
        elbow: Vector3(-.5, -.2, 1),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.43, 1.43, .53),
        elbow: Vector3(-.5, -.2, 1),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.1, 1.41, .72),
      elbow: Vector3(-.5, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Raise, then open out',
    back: 'Back the same way',
    liftsFirst: true,
    yaw: -55,
    mat: (-.4, .7),
    matWidth: 0.9,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Dumbbell_Scaption': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.1, .91, .27),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.45, 1.44, .48),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.37, 1.1, .44),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.4, .65),
    matWidth: 0.9,
    gear: (stage, body) => stage.dumbbells(body),
  ),
  'Single_Dumbbell_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, .93, .04),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.5, 1.6, .04),
      elbow: Vector3(-.2, -.3, 1),
      ankle: Vector3(0, .09, .2),
    ),
    handVia: Vector3(.48, 1.17, .04),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, .7),
    gear: (stage, body) {
      final arm = body.arms.first;
      final along = (arm.tip - arm.joint)
        ..z = 0
        ..normalize();
      stage.dumbbell(body.hands + along * .05, along);
    },
  ),
  'Standing_Dumbbell_Straight-Arm_Front_Delt_Raise_Above_Head': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, .92, .2),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.53, 1.42, .2),
        elbow: Vector3(0, -.2, 1),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.94, .22),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, .7),
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'Standing_Front_Barbell_Raise_Over_Head': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, .91, .26),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.53, 1.42, .26),
        elbow: Vector3(0, -.2, 1),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.92, .26),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, .7),
    gear: (stage, body) => stage.barbell(body.rightHand, half: .75, plate: .14),
  ),
  'One-Arm_Side_Laterals': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 4,
      hand: Vector3(.08, .91, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 4,
      hand: Vector3(.12, 1.41, .72),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    handVia: Vector3(.11, 1.04, .57),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -65,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0), false),
  ),
  'Power_Partials': Motion(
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
      hand: Vector3(.11, 1.08, .61),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.1, .96, .47),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -65,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Lateral_Raise_-_With_Bands': Motion(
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
    matWidth: 0.9,
    gear: (stage, body) {
      for (final arm in body.arms) {
        stage.band(Vector3(.03, .02, .14 * arm.tip.z.sign), arm.tip);
      }
    },
  ),
  'Crucifix': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.04, 1.36, .73),
      elbow: Vector3(-.6, -1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.04, 1.42, .73),
      elbow: Vector3(-.6, -1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Hold the arms up',
    back: 'Keep holding',
    liftsFirst: true,
    yaw: -65,
    matWidth: 0.9,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Iron_Cross': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: -2,
      hand: Vector3(.04, 1.42, .73),
      elbow: Vector3(-.6, -1, 0),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.22, .58),
      lean: 24,
      hand: Vector3(.55, 1.0, .12),
      elbow: Vector3(-.2, -.8, 1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.5, 1.2, .55),
    out: 'Squat, arms to the front',
    back: 'Stand up, arms out',
    yaw: -55,
    mat: (-.6, .7),
    matWidth: 0.9,
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Standing_Low-Pulley_Deltoid_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.2, .92, .04),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, 1.41, .72),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    handVia: Vector3(.25, 1.04, .5),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -60,
    matWidth: 1.9,
    gear: (stage, body) => stage
      ..box(
        Vector3(.2, .35, -.86),
        Vector3(.14, .7, .1),
        Tone.frame,
        behind: stage.depthOf(Vector3(0, 0, -1)) < 0,
      )
      ..rod(Vector3(.2, .15, -.8), body.rightHand, radius: .006),
  ),
  'Bent_Over_Low-Pulley_Side_Lateral': Motion(
    start: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(.32, .5, -.02),
      elbow: Vector3(-1, .3, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.12, .52, -.16), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(.32, 1, .7),
      elbow: Vector3(-1, .3, 0),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.12, .52, -.16), elbow: Vector3(-1, 0, -.6)),
    ),
    handVia: Vector3(.34, .62, .5),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, .65),
    matWidth: 1.9,
    gear: (stage, body) => stage
      ..box(
        Vector3(.32, .35, -.86),
        Vector3(.14, .7, .1),
        Tone.frame,
        behind: stage.depthOf(Vector3(0, 0, -1)) < 0,
      )
      ..rod(Vector3(.32, .15, -.8), body.rightHand, radius: .006),
  ),
  'Bent_Over_Dumbbell_Rear_Delt_Raise_With_Head_On_Bench': Motion(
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
    mat: (-.4, .9),
    gear: (stage, body) => stage
      ..box(Vector3(.62, .42, 0), Vector3(.1, .84, .2), Tone.frame)
      ..box(Vector3(.62, .88, 0), Vector3(.34, .07, .4), Tone.pad)
      ..dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Barbell_Rear_Delt_Row': Motion(
    start: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(.3, .52, .44),
      elbow: Vector3(-.2, .6, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.2, .86),
      lean: 75,
      hand: Vector3(.27, .8, .47),
      elbow: Vector3(-.2, .6, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.4, .6),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Seated_Bent-Over_Rear_Delt_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 75,
      hand: Vector3(.55, .16, .12),
      elbow: Vector3(-1, .3, 0),
      ankle: Vector3(.38, .09, .08),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 75,
      hand: Vector3(.5, .7, .7),
      elbow: Vector3(-1, .3, 0),
      ankle: Vector3(.38, .09, .08),
    ),
    handVia: Vector3(.52, .3, .53),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.35, .85),
    gear: (stage, body) {
      stage
        ..seat()
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Reverse_Flyes_With_External_Rotation': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.24, .42, .2),
      elbow: Vector3(-.4, .8, 1),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    steps: [
      Pose(
        hip: Vector2(-.2, .62),
        lean: 50,
        hand: Vector3(.24, .72, .5),
        elbow: Vector3(-.3, .8, 1),
        ankle: Vector3(-.62, .13, .14),
        knee: Vector3(1, -.3, .2),
        toes: -40,
      ),
    ],
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.46, 1.12, .5),
      elbow: Vector3(-.6, -.2, 1),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    out: 'Lift, then rotate up',
    back: 'Lower',
    liftsFirst: true,
    yaw: 50,
    mat: (-.85, .7),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..chestPad(body)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Straight_Raises_on_Incline_Bench': Motion(
    start: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.24, .41, .22),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    end: Pose(
      hip: Vector2(-.2, .62),
      lean: 50,
      hand: Vector3(.7, 1.14, .22),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(-.62, .13, .14),
      knee: Vector3(1, -.3, .2),
      toes: -40,
    ),
    handVia: Vector3(.6, .64, .22),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-.85, .9),
    gear: (stage, body) {
      stage
        ..chestPad(body)
        ..barbell(body.rightHand, half: .75, plate: .14);
    },
  ),
  'Front_Incline_Dumbbell_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(.09, .74, .2),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(.42, .09, .2),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.12, 1.32, .2),
      elbow: Vector3(0, -.2, 1),
      ankle: Vector3(.42, .09, .2),
    ),
    handVia: Vector3(.1, 1.08, .2),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Dumbbell_Lying_Rear_Lateral_Raise': Motion(
    start: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.04, .4, .22),
      elbow: Vector3(-.4, .5, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    end: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.04, .96, .73),
      elbow: Vector3(-.4, .5, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
    ),
    handVia: Vector3(.04, .55, .6),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-1.4, .5),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..box(Vector3(-.75, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.15, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.45, .815, 0), Vector3(.98, .07, .28), Tone.pad)
        ..dumbbells(body, Vector3(1, 0, 0));
    },
  ),
  'Dumbbell_Lying_One-Arm_Rear_Lateral_Raise': Motion(
    start: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.04, .4, .22),
      elbow: Vector3(-.4, .5, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      left: Side(hand: Vector3(-.1, .66, -.2), elbow: Vector3(-1, .2, -.6)),
    ),
    end: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.04, .96, .73),
      elbow: Vector3(-.4, .5, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      left: Side(hand: Vector3(-.1, .66, -.2), elbow: Vector3(-1, .2, -.6)),
    ),
    handVia: Vector3(.04, .55, .6),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-1.4, .5),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..box(Vector3(-.75, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.15, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.45, .815, 0), Vector3(.98, .07, .28), Tone.pad)
        ..dumbbells(body, Vector3(1, 0, 0), false);
    },
  ),
  'One-Arm_Incline_Lateral_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .57),
      lean: -45,
      hand: Vector3(.06, .8, .12),
      elbow: Vector3(-.3, .3, 1),
      ankle: Vector3(.5, .09, .1),
      roll: -78,
      left: Side(
        hand: Vector3(-.3, .72, -.42),
        elbow: Vector3(0, -.5, -1),
        ankle: Vector3(.42, .09, -.16),
      ),
    ),
    end: Pose(
      hip: Vector2(0, .57),
      lean: -45,
      hand: Vector3(-.0, 1.5, .1),
      elbow: Vector3(-.3, .3, 1),
      ankle: Vector3(.5, .09, .1),
      roll: -78,
      left: Side(
        hand: Vector3(-.3, .72, -.42),
        elbow: Vector3(0, -.5, -1),
        ankle: Vector3(.42, .09, -.16),
      ),
    ),
    handVia: Vector3(.18, 1.2, .14),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.6, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..box(
          Vector3(-.3, .6, .02),
          Vector3(.76, .06, .3),
          Tone.pad,
          angle: -45,
          behind: true,
        )
        ..dumbbells(body, Vector3(0, 0, 1), false);
    },
  ),
  'Barbell_Incline_Shoulder_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.36, 1.37, .27),
      elbow: Vector3(.3, -.8, .8),
      ankle: Vector3(.42, .09, .2),
      curl: 0,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.34, 1.44, .27),
      elbow: Vector3(.3, -.8, .8),
      ankle: Vector3(.42, .09, .2),
      curl: 22,
    ),
    out: 'Push the shoulders up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -65,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..barbell(body.rightHand);
    },
  ),
  'Smith_Incline_Shoulder_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.36, 1.37, .27),
      elbow: Vector3(.3, -.8, .8),
      ankle: Vector3(.42, .09, .2),
      curl: 0,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.34, 1.44, .27),
      elbow: Vector3(.3, -.8, .8),
      ankle: Vector3(.42, .09, .2),
      curl: 22,
    ),
    out: 'Push the shoulders up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -65,
    mat: (-.45, .7),
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(-.35)
        ..seat()
        ..backrest(body, .72)
        ..barbell(body.rightHand);
    },
  ),
  'Dumbbell_Incline_Shoulder_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.36, 1.37, .27),
      elbow: Vector3(.3, -.8, .8),
      ankle: Vector3(.42, .09, .2),
      curl: 0,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: -50,
      hand: Vector3(-.34, 1.44, .27),
      elbow: Vector3(.3, -.8, .8),
      ankle: Vector3(.42, .09, .2),
      curl: 22,
    ),
    out: 'Push the shoulders up',
    back: 'Lower',
    liftsFirst: true,
    yaw: -65,
    mat: (-.45, .7),
    gear: (stage, body) {
      stage
        ..seat()
        ..backrest(body, .72)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
  ),
  'Dumbbell_One-Arm_Upright_Row': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.13, .92, .15),
      elbow: Vector3(-.2, .3, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.33, .15),
      elbow: Vector3(-.1, .7, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1), false),
  ),
  'Smith_Machine_One-Arm_Upright_Row': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.13, .92, .12),
      elbow: Vector3(-.2, .3, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.13, 1.33, .14),
      elbow: Vector3(-.1, .7, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    out: 'Pull',
    back: 'Lower',
    liftsFirst: true,
    matWidth: 1.2,
    gear: (stage, body) {
      stage
        ..smithRails(.13)
        ..barbell(body.rightHand);
    },
  ),
  'Cuban_Press': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.04, 1.15, .47),
      elbow: Vector3(0, .5, 1),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.27, 1.41, .47),
        elbow: Vector3(-.3, 0, 1),
        ankle: Vector3(0, .09, .12),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.03, 1.66, .47),
        elbow: Vector3(0, -.4, 1),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0, 1.92, .26),
      elbow: Vector3(0, -.7, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Rotate up, then press',
    back: 'Lower',
    liftsFirst: true,
    yaw: -60,
    gear: (stage, body) => stage.dumbbells(body, Vector3(0, 0, 1)),
  ),
  'Rack_Delivery': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.1, 1.18, .32),
      elbow: Vector3(0, .5, 1),
      ankle: Vector3(0, .09, .12),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.29, 1.3, .3),
        elbow: Vector3(.1, 0, 1),
        ankle: Vector3(0, .09, .12),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.17, 1.42, .27),
      elbow: Vector3(.5, -.7, 1),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Turn the elbows under',
    back: 'Back',
    liftsFirst: true,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'External_Rotation_with_Cable': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.2, 1.15, .0),
      elbow: Vector3(-.3, -1, .1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, 1.15, .45),
      elbow: Vector3(-.3, -1, .1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    handVia: Vector3(.28, 1.15, .24),
    out: 'Rotate out',
    back: 'Let back',
    liftsFirst: true,
    yaw: -35,
    matWidth: 2,
    gear: (stage, body) => stage
      ..box(
        Vector3(0.12, 0.61, -0.9),
        Vector3(.14, 1.22, .1),
        Tone.frame,
        behind: stage.depthOf(Vector3(0, 0, -0.9)) < 0,
      )
      ..rod(Vector3(0.12, 1.12, -0.9), body.rightHand, radius: .006)
      ..rod(
        body.rightHand - Vector3(0, .05, 0),
        body.rightHand + Vector3(0, .05, 0),
        radius: .016,
      ),
  ),
  'External_Rotation_with_Band': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.2, 1.15, .0),
      elbow: Vector3(-.3, -1, .1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, 1.15, .45),
      elbow: Vector3(-.3, -1, .1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    handVia: Vector3(.28, 1.15, .24),
    out: 'Rotate out',
    back: 'Let back',
    liftsFirst: true,
    yaw: -35,
    matWidth: 2,
    gear: (stage, body) => stage
      ..box(
        Vector3(0.12, .6, -0.9),
        Vector3(.1, 1.2, .1),
        Tone.frame,
        behind: stage.depthOf(Vector3(0, 0, -0.9)) < 0,
      )
      ..band(Vector3(0.12, 1.12, -0.9), body.rightHand),
  ),
  'Internal_Rotation_with_Band': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.12, 1.15, .45),
      elbow: Vector3(-.3, -1, .1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.2, 1.15, 0),
      elbow: Vector3(-.3, -1, .1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    handVia: Vector3(.28, 1.15, .24),
    out: 'Rotate in',
    back: 'Let back',
    liftsFirst: true,
    yaw: -35,
    matWidth: 2,
    gear: (stage, body) => stage
      ..box(
        Vector3(0.12, .6, 0.9),
        Vector3(.1, 1.2, .1),
        Tone.frame,
        behind: stage.depthOf(Vector3(0, 0, 0.9)) < 0,
      )
      ..band(Vector3(0.12, 1.12, 0.9), body.rightHand),
  ),
  'Cable_Internal_Rotation': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(.12, .74, .45),
      elbow: Vector3(-.3, -1, .1),
      ankle: Vector3(.42, .09, .15),
      left: Side(hand: Vector3(.25, .62, -.2), elbow: Vector3(-1, 0, -.6)),
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 0,
      hand: Vector3(.22, .76, .02),
      elbow: Vector3(-.3, -1, .1),
      ankle: Vector3(.42, .09, .15),
      left: Side(hand: Vector3(.25, .62, -.2), elbow: Vector3(-1, 0, -.6)),
    ),
    handVia: Vector3(.28, .74, .24),
    out: 'Rotate in',
    back: 'Let back',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, .7),
    matWidth: 2,
    gear: (stage, body) {
      stage
        ..seat()
        ..box(
          Vector3(0.12, 0.6, 0.9),
          Vector3(.14, 1.2, .1),
          Tone.frame,
          behind: stage.depthOf(Vector3(0, 0, 0.9)) < 0,
        )
        ..rod(Vector3(0.12, 0.72, 0.9), body.rightHand, radius: .006)
        ..rod(
          body.rightHand - Vector3(0, .05, 0),
          body.rightHand + Vector3(0, .05, 0),
          radius: .016,
        );
    },
  ),
  'External_Rotation': Motion(
    start: Pose(
      hip: Vector2(.4, .6),
      lean: -90,
      hand: Vector3(.24, .62, -.27),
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
      hand: Vector3(.24, .98, -.16),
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
    out: 'Rotate out',
    back: 'Let back',
    liftsFirst: true,
    yaw: 130,
    mat: (-.6, 1.1),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..box(Vector3(-.16, .19, 0), Vector3(.08, .38, .26), Tone.frame)
        ..box(Vector3(.46, .19, 0), Vector3(.08, .38, .26), Tone.frame)
        ..box(Vector3(.2, .415, -.04), Vector3(1.2, .07, .36), Tone.pad)
        ..dumbbells(body, Vector3(1, 0, 0), false);
    },
  ),
  'Car_Drivers': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.48, 1.520, 0.058),
      elbow: Vector3(-.3, -.6, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.48, 1.200, -0.058)),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.48, 1.458, 0.139),
        elbow: Vector3(-.3, -.6, 1),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(.48, 1.262, -0.139)),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.48, 1.360, 0.170),
        elbow: Vector3(-.3, -.6, 1),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(.48, 1.360, -0.170)),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(.48, 1.262, 0.139),
        elbow: Vector3(-.3, -.6, 1),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(.48, 1.458, -0.139)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.48, 1.200, 0.058),
      elbow: Vector3(-.3, -.6, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(.48, 1.520, -0.058)),
    ),
    out: 'Turn right',
    back: 'Turn left',
    yaw: -40,
    mat: (-.4, .65),
    gear: (stage, body) =>
        stage.disc(body.hands, .18, .04, axis: Vector3(1, 0, 0)),
  ),
  'Kettlebell_Pirate_Ships': Motion(
    start: Pose(
      hip: Vector2(0, .91),
      lean: 0,
      hand: Vector3(0.34, 1.55, -0.31),
      elbow: Vector3(-.4, -.4, 1),
      ankle: Vector3(0, .09, .26),
      twist: -50,
      left: Side(hand: Vector3(0.34, 1.55, -0.41)),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .91),
        lean: 0,
        hand: Vector3(0.36, 1.13, -0.25),
        elbow: Vector3(-.4, -.4, 1),
        ankle: Vector3(0, .09, .26),
        twist: -35,
        left: Side(hand: Vector3(0.36, 1.13, -0.35)),
      ),
      Pose(
        hip: Vector2(0, .91),
        lean: 0,
        hand: Vector3(0.22, 0.93, 0.05),
        elbow: Vector3(-.4, -.4, 1),
        ankle: Vector3(0, .09, .26),
        twist: 0,
        left: Side(hand: Vector3(0.22, 0.93, -0.05)),
      ),
      Pose(
        hip: Vector2(0, .91),
        lean: 0,
        hand: Vector3(0.36, 1.13, 0.35),
        elbow: Vector3(-.4, -.4, 1),
        ankle: Vector3(0, .09, .26),
        twist: 35,
        left: Side(hand: Vector3(0.36, 1.13, 0.25)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .91),
      lean: 0,
      hand: Vector3(0.34, 1.55, 0.41),
      elbow: Vector3(-.4, -.4, 1),
      ankle: Vector3(0, .09, .26),
      twist: 50,
      left: Side(hand: Vector3(0.34, 1.55, 0.31)),
    ),
    out: 'Swing right',
    back: 'Swing left',
    yaw: -35,
    mat: (-.5, .6),
    matWidth: 1,
    gear: (stage, body) => stage.kettlebell(
      body.hands,
      ((body.hands - Vector3(0, 1.38, 0))..normalize()),
    ),
  ),
  'Kettlebell_Halo': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0.27, 1.5, 0.05),
      elbow: Vector3(.5, -.5, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.27, 1.5, -0.05)),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(0.05, 1.6, 0.3),
        elbow: Vector3(.3, -.2, 1),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(0.05, 1.6, 0.2)),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(-0.2, 1.6, 0.05),
        elbow: Vector3(.6, .5, 1),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(-0.2, 1.6, -0.05)),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(0.05, 1.6, -0.2),
        elbow: Vector3(.3, -.2, 1),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(0.05, 1.6, -0.3)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0.27, 1.5, 0.05),
      elbow: Vector3(.5, -.5, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.27, 1.5, -0.05)),
    ),
    out: 'Circle the head',
    back: 'Back around',
    yaw: -35,
    gear: (stage, body) => stage.kettlebell(body.hands, Vector3(0, 1, 0)),
  ),
  'Kettlebell_Halo_With_Overhead_Extension': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0.27, 1.4, 0.05),
      elbow: Vector3(.5, -.5, 1),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.27, 1.4, -0.05)),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(0.05, 1.6, 0.3),
        elbow: Vector3(.3, -.2, 1),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(0.05, 1.6, 0.2)),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(-0.24, 1.6, 0.05),
        elbow: Vector3(.8, .6, .8),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(-0.24, 1.6, -0.05)),
      ),
      Pose(
        hip: Vector2(0, .94),
        lean: 0,
        hand: Vector3(-0.16, 1.8, 0.05),
        elbow: Vector3(1, .3, .8),
        ankle: Vector3(0, .09, .12),
        left: Side(hand: Vector3(-0.16, 1.8, -0.05)),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(0.02, 1.93, 0.05),
      elbow: Vector3(.9, 0, .8),
      ankle: Vector3(0, .09, .12),
      left: Side(hand: Vector3(0.02, 1.93, -0.05)),
    ),
    out: 'Around the head, then up',
    back: 'Back the same way',
    liftsFirst: true,
    yaw: -35,
    gear: (stage, body) => stage.kettlebell(body.hands, Vector3(0, 1, 0)),
  ),
  'Kettlebell_Turkish_Get-Up_Lunge_style': Motion(
    start: Pose(
      hip: Vector2(0, .11),
      lean: -90,
      hand: Vector3(-.5, .66, .2),
      elbow: Vector3(.3, -.3, 1),
      ankle: Vector3(.42, .09, .14),
      knee: Vector3(0, 1, .1),
      toes: 0,
      left: Side(
        hand: Vector3(-.35, .05, -.62),
        elbow: Vector3(0, 0, -1),
        ankle: Vector3(.74, .1, -.18),
        knee: Vector3(0, 1, -.1),
        toes: 60,
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .13),
        lean: -28,
        hand: Vector3(-.22, 1.13, .2),
        elbow: Vector3(.3, -.3, 1),
        ankle: Vector3(.42, .09, .14),
        knee: Vector3(0, 1, .1),
        toes: 0,
        left: Side(
          hand: Vector3(-.42, .05, -.38),
          elbow: Vector3(-1, .2, -.4),
          ankle: Vector3(.74, .1, -.18),
          knee: Vector3(0, 1, -.1),
          toes: 60,
        ),
      ),
      Pose(
        hip: Vector2(.06, .34),
        lean: -12,
        hand: Vector3(0, 1.36, .2),
        elbow: Vector3(.3, -.3, 1),
        ankle: Vector3(.42, .09, .14),
        knee: Vector3(1, .6, .1),
        toes: 0,
        left: Side(
          hand: Vector3(-.3, .05, -.4),
          elbow: Vector3(-1, .2, -.4),
          ankle: Vector3(.34, .13, -.18),
          knee: Vector3(1, .5, -.2),
          toes: 0,
        ),
      ),
      Pose(
        hip: Vector2(.06, .43),
        lean: -3,
        hand: Vector3(.06, 1.43, .2),
        elbow: Vector3(.3, -.3, 1),
        ankle: Vector3(.42, .09, .14),
        knee: Vector3(1, .4, .1),
        toes: 0,
        left: Side(
          hand: Vector3(-.25, .2, -.42),
          elbow: Vector3(-1, .1, -.4),
          ankle: Vector3(0, .16, -.17),
          knee: Vector3(1, -.2, -.2),
          toes: -30,
        ),
      ),
      Pose(
        hip: Vector2(.06, .52),
        lean: 6,
        hand: Vector3(.1, 1.5, .2),
        elbow: Vector3(.3, -.3, 1),
        ankle: Vector3(.42, .09, .14),
        knee: Vector3(1, .2, .1),
        toes: 0,
        left: Side(
          hand: Vector3(-.02, .55, -.4),
          elbow: Vector3(-1, .1, -.4),
          ankle: Vector3(-.3, .15, -.14),
          knee: Vector3(1, -.8, -.1),
          toes: -60,
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(.3, .94),
      lean: 0,
      hand: Vector3(.3, 1.93, .2),
      elbow: Vector3(.3, -.3, 1),
      ankle: Vector3(.4, .09, .14),
      knee: Vector3(1, 0, .1),
      toes: 0,
      left: Side(
        hand: Vector3(.3, 1.02, -.5),
        elbow: Vector3(-1, .1, -.4),
        ankle: Vector3(.3, .09, -.14),
        knee: Vector3(1, 0, -.1),
        toes: 0,
      ),
    ),
    out: 'Get up',
    back: 'Back down',
    liftsFirst: true,
    yaw: -35,
    mat: (-.9, 1),
    matWidth: 1.3,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(-.6, -.6, .5)),
  ),
  'Kettlebell_Turkish_Get-Up_Squat_style': Motion(
    start: Pose(
      hip: Vector2(0, .11),
      lean: -90,
      hand: Vector3(-.5, .66, .2),
      elbow: Vector3(.3, -.3, 1),
      ankle: Vector3(.42, .09, .14),
      knee: Vector3(0, 1, .1),
      toes: 0,
      left: Side(
        hand: Vector3(-.35, .05, -.62),
        elbow: Vector3(0, 0, -1),
        ankle: Vector3(.86, .1, -.18),
        knee: Vector3(0, 1, -.1),
        toes: 60,
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(0, .13),
        lean: -28,
        hand: Vector3(-.22, 1.13, .2),
        elbow: Vector3(.3, -.3, 1),
        ankle: Vector3(.42, .09, .14),
        knee: Vector3(0, 1, .1),
        toes: 0,
        left: Side(
          hand: Vector3(-.42, .05, -.38),
          elbow: Vector3(-1, .2, -.4),
          ankle: Vector3(.86, .1, -.18),
          knee: Vector3(0, 1, -.1),
          toes: 60,
        ),
      ),
      Pose(
        hip: Vector2(.02, .22),
        lean: -8,
        hand: Vector3(-.05, 1.27, .2),
        elbow: Vector3(.3, -.3, 1),
        ankle: Vector3(.42, .09, .14),
        knee: Vector3(0, 1, .1),
        toes: 0,
        left: Side(
          hand: Vector3(-.35, .05, -.4),
          elbow: Vector3(-1, .2, -.4),
          ankle: Vector3(.5, .1, -.16),
          knee: Vector3(.5, 1, -.2),
          toes: 10,
        ),
      ),
      Pose(
        hip: Vector2(.12, .36),
        lean: 20,
        hand: Vector3(.28, 1.4, .2),
        elbow: Vector3(.3, -.3, 1),
        ankle: Vector3(.42, .09, .14),
        knee: Vector3(1, .5, .3),
        toes: 0,
        left: Side(
          hand: Vector3(0, .55, -.5),
          elbow: Vector3(-1, .2, -.4),
          ankle: Vector3(.42, .09, -.14),
          knee: Vector3(1, .5, -.3),
          toes: 0,
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(.3, .94),
      lean: 0,
      hand: Vector3(.3, 1.93, .2),
      elbow: Vector3(.3, -.3, 1),
      ankle: Vector3(.4, .09, .14),
      knee: Vector3(1, 0, .1),
      toes: 0,
      left: Side(
        hand: Vector3(.3, 1.02, -.5),
        elbow: Vector3(-1, .1, -.4),
        ankle: Vector3(.3, .09, -.14),
        knee: Vector3(1, 0, -.1),
        toes: 0,
      ),
    ),
    out: 'Get up',
    back: 'Back down',
    liftsFirst: true,
    yaw: -35,
    mat: (-.9, 1),
    matWidth: 1.3,
    gear: (stage, body) =>
        stage.kettlebells(body, left: false, way: Vector3(-.6, -.6, .5)),
  ),
  'Isometric_Neck_Exercise_-_Front_And_Back': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.13, 1.66, .05),
      elbow: Vector3(.3, -.6, 1),
      ankle: Vector3(0, .09, .12),
      nod: -3,
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.14, 1.63, .05),
      elbow: Vector3(.3, -.6, 1),
      ankle: Vector3(0, .09, .12),
      nod: 6,
    ),
    out: 'Push into the hands',
    back: 'Relax',
    liftsFirst: true,
    yaw: -40,
    gear: (stage, body) {},
  ),
  'Isometric_Neck_Exercise_-_Sides': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.02, 1.68, .13),
      elbow: Vector3(0, -.4, 1),
      ankle: Vector3(0, .09, .12),
      tilt: -2,
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(0, .94),
      lean: 0,
      hand: Vector3(.02, 1.66, .16),
      elbow: Vector3(0, -.4, 1),
      ankle: Vector3(0, .09, .12),
      tilt: 4,
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    out: 'Push into the hand',
    back: 'Relax',
    liftsFirst: true,
    yaw: -60,
    gear: (stage, body) {},
  ),
  'Lying_Face_Down_Plate_Neck_Resistance': Motion(
    start: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.22, .97, .15),
      elbow: Vector3(-.3, .3, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      nod: 35,
    ),
    end: Pose(
      hip: Vector2(-.45, .93),
      lean: 90,
      hand: Vector3(.24, 1.08, .15),
      elbow: Vector3(-.3, .3, 1),
      ankle: Vector3(-1.29, .93, .1),
      knee: Vector3(0, -1, .1),
      toes: -75,
      nod: -12,
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-1.4, .6),
    matWidth: 0.9,
    gear: (stage, body) {
      stage
        ..box(Vector3(-.75, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.15, .39, 0), Vector3(.08, .78, .26), Tone.frame)
        ..box(Vector3(-.45, .815, 0), Vector3(.98, .07, .28), Tone.pad)
        ..disc(
          body.shoulders + body.headUp * .2 + Vector3(0, .13, 0),
          .15,
          .035,
          axis: Vector3(0, 1, 0),
        );
    },
  ),
  'Lying_Face_Up_Plate_Neck_Resistance': Motion(
    start: Pose(
      hip: Vector2(.55, .56),
      lean: -90,
      hand: Vector3(-.17, .6, .15),
      elbow: Vector3(.2, .3, 1),
      ankle: Vector3(.95, .09, .19),
      nod: -25,
    ),
    end: Pose(
      hip: Vector2(.55, .56),
      lean: -90,
      hand: Vector3(-.15, .74, .15),
      elbow: Vector3(.2, .3, 1),
      ankle: Vector3(.95, .09, .19),
      nod: 22,
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 45,
    mat: (-.5, 1.1),
    matWidth: 0.9,
    gear: (stage, body) => stage
      ..flatBench()
      ..disc(
        body.shoulders + body.headUp * .2 + Vector3(0, .12, 0),
        .15,
        .035,
        axis: Vector3(0, 1, 0),
      ),
  ),
  'Seated_Head_Harness_Neck_Resistance': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 58,
      hand: Vector3(.36, .56, .22),
      elbow: Vector3(-1, .2, .7),
      ankle: Vector3(.42, .09, .22),
      knee: Vector3(1, 0, .3),
      nod: 42,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 58,
      hand: Vector3(.36, .56, .22),
      elbow: Vector3(-1, .2, .7),
      ankle: Vector3(.42, .09, .22),
      knee: Vector3(1, 0, .3),
      nod: -8,
    ),
    out: 'Raise',
    back: 'Lower',
    liftsFirst: true,
    yaw: -40,
    mat: (-.4, .85),
    gear: (stage, body) {
      final head = body.shoulders + body.headUp * .22;
      stage
        ..seat()
        ..rod(head, Vector3(head.x, .42, 0), radius: .008)
        ..disc(Vector3(head.x, .34, 0), .13, .04);
    },
  ),
  'Low_Pulley_Row_To_Neck': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 4,
      hand: Vector3(.45, .92, .06),
      elbow: Vector3(-.2, .2, 1),
      ankle: Vector3(.56, .3, .12),
      knee: Vector3(0, 1, .1),
      toes: 60,
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 0,
      hand: Vector3(.12, 1.16, .2),
      elbow: Vector3(-.2, .2, 1),
      ankle: Vector3(.56, .3, .12),
      knee: Vector3(0, 1, .1),
      toes: 60,
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, 1.15),
    gear: (stage, body) {
      final knot = body.hands + Vector3(.13, -.02, 0);
      stage
        ..box(Vector3(-.1, .2, 0), Vector3(.1, .4, .12), Tone.frame)
        ..box(Vector3(-.1, .42, 0), Vector3(.4, .07, .3), Tone.pad)
        ..box(
          Vector3(.66, .32, 0),
          Vector3(.05, .3, .44),
          Tone.frame,
          angle: 15,
          behind: false,
        )
        ..cable(.85, .3, [knot])
        ..rope(body, knot);
    },
  ),
  'Cable_Rope_Rear-Delt_Rows': Motion(
    start: Pose(
      hip: Vector2(-.1, .55),
      lean: 4,
      hand: Vector3(.45, .95, .06),
      elbow: Vector3(-.2, .2, 1),
      ankle: Vector3(.56, .3, .12),
      knee: Vector3(0, 1, .1),
      toes: 60,
    ),
    end: Pose(
      hip: Vector2(-.1, .55),
      lean: 0,
      hand: Vector3(.08, 1.02, .24),
      elbow: Vector3(-.2, .2, 1),
      ankle: Vector3(.56, .3, .12),
      knee: Vector3(0, 1, .1),
      toes: 60,
    ),
    out: 'Pull',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 50,
    mat: (-.45, 1.15),
    gear: (stage, body) {
      final knot = body.hands + Vector3(.13, -.02, 0);
      stage
        ..box(Vector3(-.1, .2, 0), Vector3(.1, .4, .12), Tone.frame)
        ..box(Vector3(-.1, .42, 0), Vector3(.4, .07, .3), Tone.pad)
        ..box(
          Vector3(.66, .32, 0),
          Vector3(.05, .3, .44),
          Tone.frame,
          angle: 15,
          behind: false,
        )
        ..cable(.85, .6, [knot])
        ..rope(body, knot);
    },
  ),
  'Back_Flyes_-_With_Bands': Motion(
    start: Pose(
      hip: Vector2(-.05, .94),
      lean: 0,
      hand: Vector3(.46, 1.38, .1),
      elbow: Vector3(0, -.6, 1),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.05, .94),
      lean: 0,
      hand: Vector3(.05, 1.4, .72),
      elbow: Vector3(0, -.6, 1),
      ankle: Vector3(0, .09, .12),
    ),
    handVia: Vector3(.37, 1.39, .5),
    out: 'Open up',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: 125,
    mat: (-.4, 1.05),
    matWidth: 0.9,
    gear: (stage, body) {
      stage.box(
        Vector3(.95, .8, 0),
        Vector3(.08, 1.6, .08),
        Tone.frame,
        behind: stage.depthOf(Vector3(1, 0, 0)) < 0,
      );
      for (final arm in body.arms) {
        stage.band(Vector3(.92, 1.35, 0), arm.tip);
      }
    },
  ),
  'Landmine_Linear_Jammer': Motion(
    start: Pose(
      hip: Vector2(-.22, .62),
      lean: 22,
      hand: Vector3(.2, 1.02, .14),
      elbow: Vector3(-.4, -1, .5),
      ankle: Vector3(-.05, .09, .2),
      knee: Vector3(1, 0, .3),
    ),
    end: Pose(
      hip: Vector2(-.05, .92),
      lean: 14,
      hand: Vector3(.48, 1.66, .14),
      elbow: Vector3(-.4, -1, .5),
      ankle: Vector3(-.05, .09, .2),
      knee: Vector3(1, 0, .3),
    ),
    out: 'Stand up and press',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.6, 1.7),
    gear: (stage, body) {
      final hand = body.hands;
      final foot = Vector3(1.55, .05, 0);
      final along = (hand - foot).normalized();
      stage
        ..rod(foot, hand + along * .08, radius: .016)
        ..disc(hand - along * .16, .17, .05, axis: along)
        ..handle(hand, .15);
    },
  ),
  'Single-Arm_Linear_Jammer': Motion(
    start: Pose(
      hip: Vector2(-.1, .82),
      lean: 14,
      hand: Vector3(.24, 1.24, .14),
      elbow: Vector3(-.4, -1, .5),
      ankle: Vector3(-.05, .09, .2),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    end: Pose(
      hip: Vector2(-.05, .92),
      lean: 14,
      hand: Vector3(.5, 1.66, .1),
      elbow: Vector3(-.4, -1, .5),
      ankle: Vector3(-.05, .09, .2),
      knee: Vector3(1, 0, .3),
      left: Side(hand: Vector3(-.02, .94, -.28), elbow: Vector3(-1, 0, -.5)),
    ),
    out: 'Press',
    back: 'Lower',
    liftsFirst: true,
    yaw: -30,
    mat: (-.6, 1.7),
    gear: (stage, body) {
      final hand = body.rightHand;
      final foot = Vector3(1.55, .05, 0);
      final along = (hand - foot).normalized();
      stage
        ..rod(foot, hand + along * .08, radius: .016)
        ..disc(hand - along * .16, .17, .05, axis: along);
    },
  ),
  'Battling_Ropes': Motion(
    start: Pose(
      hip: Vector2(-.12, .82),
      lean: 18,
      hand: Vector3(.48, 1.36, .2),
      elbow: Vector3(-.7, -.7, .4),
      ankle: Vector3(-.02, .09, .18),
      left: Side(hand: Vector3(.34, .92, -.2)),
    ),
    end: Pose(
      hip: Vector2(-.12, .82),
      lean: 18,
      hand: Vector3(.34, .92, .2),
      elbow: Vector3(-.7, -.7, .4),
      ankle: Vector3(-.02, .09, .18),
      left: Side(hand: Vector3(.48, 1.36, -.2)),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: -35,
    mat: (-.5, 2.2),
    matWidth: 0.9,
    gear: (stage, body) {
      for (final arm in body.arms) {
        final hand = arm.tip;
        final lift = (hand.y - 1.14) * 1.4;
        Vector3 point(int i) {
          final u = i / 5;
          return Vector3(
            hand.x + (2.1 - hand.x) * u,
            hand.y * (1 - u) * (1 - u) +
                .03 +
                lift * [0, .3, -.35, .25, .1, 0][i] * .6 +
                (i == 2 || i == 3 ? .1 : 0),
            hand.z * (1 - u),
          );
        }

        for (var i = 0; i < 5; i++) {
          stage.rod(point(i), point(i + 1), radius: .02, tone: Tone.pad);
        }
      }
    },
  ),
  'Sled_Overhead_Backward_Walk': Motion(
    start: Pose(
      hip: Vector2(-.05, .9),
      lean: -6,
      hand: Vector3(-.04, 1.9, .2),
      elbow: Vector3(.3, -.3, 1),
      ankle: Vector3(.22, .09, .12),
      toes: 0,
      left: Side(ankle: Vector3(-.3, .13, -.12), toes: -25),
    ),
    steps: [
      Pose(
        hip: Vector2(-.05, .9),
        lean: -6,
        hand: Vector3(-.04, 1.9, .2),
        elbow: Vector3(.3, -.3, 1),
        ankle: Vector3(-.04, .16, .12),
        toes: -10,
        left: Side(ankle: Vector3(-.04, .09, -.12), toes: 0),
      ),
    ],
    end: Pose(
      hip: Vector2(-.05, .9),
      lean: -6,
      hand: Vector3(-.04, 1.9, .2),
      elbow: Vector3(.3, -.3, 1),
      ankle: Vector3(-.3, .13, .12),
      toes: -25,
      left: Side(ankle: Vector3(.22, .09, -.12), toes: 0),
    ),
    out: 'Step back',
    back: 'Step back',
    yaw: -35,
    mat: (-.65, 1.85),
    matWidth: 0.9,
    gear: (stage, body) {
      stage.sled(1.4);
      for (final arm in body.arms) {
        stage.rod(
          Vector3(1.05, .12, .1 * arm.tip.z.sign),
          arm.tip,
          radius: .008,
        );
      }
    },
  ),
  'Sled_Reverse_Flye': Motion(
    start: Pose(
      hip: Vector2(-.12, .88),
      lean: 8,
      hand: Vector3(.5, 1.05, .1),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(-.02, .09, .16),
    ),
    end: Pose(
      hip: Vector2(-.12, .88),
      lean: 8,
      hand: Vector3(0, 1.36, .72),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(-.02, .09, .16),
    ),
    handVia: Vector3(.38, 1.24, .5),
    out: 'Open up',
    back: 'Let go slowly',
    liftsFirst: true,
    yaw: -40,
    mat: (-.5, 1.9),
    matWidth: 1,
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
  'Kneeling_Arm_Drill': Motion(
    start: Pose(
      hip: Vector2(-.02, .5),
      lean: 4,
      hand: Vector3(.32, 1.0, .14),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.42, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      left: Side(
        ankle: Vector3(.36, .09, -.14),
        knee: Vector3(1, .3, -.1),
        toes: 0,
        hand: Vector3(-.2, .72, -.24),
      ),
    ),
    steps: [
      Pose(
        hip: Vector2(-.02, .5),
        lean: 4,
        hand: Vector3(.12, .73, .22),
        elbow: Vector3(-1, -.6, .2),
        ankle: Vector3(-.42, .1, .1),
        knee: Vector3(1, -.7, .1),
        toes: 180,
        left: Side(
          ankle: Vector3(.36, .09, -.14),
          knee: Vector3(1, .3, -.1),
          toes: 0,
          hand: Vector3(.12, .73, -.22),
        ),
      ),
    ],
    end: Pose(
      hip: Vector2(-.02, .5),
      lean: 4,
      hand: Vector3(-.2, .72, .24),
      elbow: Vector3(-1, -.6, .2),
      ankle: Vector3(-.42, .1, .1),
      knee: Vector3(1, -.7, .1),
      toes: 180,
      left: Side(
        ankle: Vector3(.36, .09, -.14),
        knee: Vector3(1, .3, -.1),
        toes: 0,
        hand: Vector3(.32, 1, -.14),
      ),
    ),
    out: 'Switch',
    back: 'Switch',
    yaw: -35,
    mat: (-.8, .65),
    gear: (stage, body) {},
  ),
  'Medicine_Ball_Scoop_Throw': Motion(
    start: Pose(
      hip: Vector2(-.3, .55),
      lean: 52,
      hand: Vector3(.14, .28, .11),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .3),
    ),
    steps: [
      Pose(
        hip: Vector2(-.16, .76),
        lean: 28,
        hand: Vector3(.32, .66, .11),
        elbow: Vector3(-.4, 0, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.5, 1.35, .11),
        elbow: Vector3(-.4, 0, 1),
        ankle: Vector3(0, .09, .2),
        knee: Vector3(1, 0, .3),
      ),
    ],
    end: Pose(
      hip: Vector2(0, .97),
      lean: -4,
      hand: Vector3(.05, 1.93, .11),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .12, .2),
      knee: Vector3(1, 0, .3),
      toes: -10,
    ),
    out: 'Throw up high',
    back: 'Catch',
    liftsFirst: true,
    yaw: -35,
    mat: (-.7, .7),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(
            0,
            .06 + (body.reach > .8 ? (body.reach - .8) * 1.4 : 0.0),
            0,
          ),
      .12,
    ),
  ),
  'Backward_Medicine_Ball_Throw': Motion(
    start: Pose(
      hip: Vector2(-.3, .55),
      lean: 52,
      hand: Vector3(.12, .3, .11),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .09, .24),
      knee: Vector3(1, 0, .3),
    ),
    steps: [
      Pose(
        hip: Vector2(-.16, .76),
        lean: 28,
        hand: Vector3(.32, .66, .11),
        elbow: Vector3(-.4, 0, 1),
        ankle: Vector3(0, .09, .24),
        knee: Vector3(1, 0, .3),
      ),
      Pose(
        hip: Vector2(0, .95),
        lean: 0,
        hand: Vector3(.5, 1.4, .11),
        elbow: Vector3(-.4, 0, 1),
        ankle: Vector3(0, .09, .24),
        knee: Vector3(1, 0, .3),
      ),
    ],
    end: Pose(
      hip: Vector2(.04, .96),
      lean: -16,
      hand: Vector3(-.22, 1.87, .11),
      elbow: Vector3(-.4, 0, 1),
      ankle: Vector3(0, .12, .24),
      knee: Vector3(1, 0, .3),
      toes: -10,
    ),
    out: 'Throw behind you',
    back: 'Turn and fetch it',
    liftsFirst: true,
    yaw: -35,
    mat: (-1.5, .7),
    gear: (stage, body) => stage.ball(
      body.hands +
          Vector3(body.reach > .8 ? (.8 - body.reach) * 4 : 0.0, .06, 0),
      .12,
    ),
  ),
};
