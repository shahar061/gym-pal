import 'package:vector_math/vector_math_64.dart';

import 'lifter_body.dart';
import 'lifter_stage.dart';

/// One exercise as a move between two poses, with the gear around it.
class Motion {
  const Motion({
    required this.start,
    required this.end,
    this.handVia,
    required this.out,
    required this.back,
    this.liftsFirst = false,
    this.yaw = -50,
    this.mat = (-.45, .45),
    required this.gear,
  });

  final Pose start;
  final Pose end;

  /// Where the right hand is halfway, when it moves in an arc.
  final Vector3? handVia;

  /// What to do on the way from [start] to [end], in a word or two.
  final String out;

  /// What to do on the way back.
  final String back;

  /// The hard part comes first, as in a curl. A squat starts the easy way.
  final bool liftsFirst;

  /// Where to look from at first, in degrees. 0 is from the lifter's right
  /// side, -90 from the front and 90 from behind.
  final double yaw;

  /// Where the mat on the floor starts and ends.
  final (double, double) mat;

  final void Function(Stage stage, Body body) gear;

  /// Where the lifter is at [t], from 0 to 1 through one rep.
  ({double reach, double work, String cue}) at(double t) {
    // Lifting is quicker than lowering, with a short stop at both ends.
    final (turn, hold, home) = liftsFirst ? (.28, .38, .86) : (.5, .56, .84);
    final reach = t < turn
        ? _ease(t / turn)
        : t < hold
        ? 1.0
        : t < home
        ? 1 - _ease((t - hold) / (home - hold))
        : 0.0;
    final double work;
    if (liftsFirst) {
      work = t < .05
          ? .35 + t / .05 * .65
          : t < hold
          ? 1
          : t < home
          ? 1 - (t - hold) / (home - hold) * .65
          : .35;
    } else {
      work = t < turn
          ? .35
          : t < hold
          ? .35 + (t - turn) / (hold - turn) * .65
          : t < home
          ? 1
          : 1 - (t - home) / (1 - home) * .65;
    }
    return (reach: reach, work: work, cue: t < hold ? out : back);
  }

  Body body(double reach) => Body(start, end, reach, handVia: handVia);

  static double _ease(double t) => t * t * (3 - 2 * t);
}

/// The exercises that have an animation, by id.
final Map<String, Motion> motions = {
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
        ..box(Vector3(-.16, .19, 0), Vector3(.08, .38, .26), Tone.frame)
        ..box(Vector3(.46, .19, 0), Vector3(.08, .38, .26), Tone.frame)
        ..box(Vector3(.1, .415, 0), Vector3(.96, .07, .28), Tone.pad)
        ..barbell(body.rightHand);
    },
  ),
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
        ..box(Vector3(-.05, .17, 0), Vector3(.1, .34, .2), Tone.frame)
        ..box(Vector3(.05, .38, 0), Vector3(.34, .07, .28), Tone.pad)
        ..backrest(body, .72)
        ..dumbbells(body, Vector3(0, 0, 1));
    },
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
    gear: (stage, body) {
      stage.rod(Vector3(0, 2.15, -.62), Vector3(0, 2.15, .62), radius: .018);
      for (final side in [1.0, -1.0]) {
        stage
          ..box(
            Vector3(0, 1.08, .64 * side),
            Vector3(.07, 2.16, .06),
            Tone.frame,
            behind: false,
          )
          ..box(Vector3(0, .03, .64 * side), Vector3(.7, .06, .08), Tone.frame);
      }
    },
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
  'Barbell_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 4,
      hand: Vector3(-.065, 1.446, .36),
      elbow: Vector3(-.5, -1, 0),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
    ),
    end: Pose(
      hip: Vector2(-.27, .47),
      lean: 38,
      hand: Vector3(-.041, .926, .36),
      elbow: Vector3(-.5, -1, 0),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -50,
    gear: (stage, body) => stage.barbell(body.at(0, -.1, 0)),
  ),
  'Romanian_Deadlift': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(.13, .91, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    end: Pose(
      hip: Vector2(-.22, .86),
      lean: 70,
      hand: Vector3(.14, .52, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: 50,
    mat: (-.4, .5),
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Leg_Press': Motion(
    start: Pose(
      hip: Vector2(0, .4),
      lean: -50,
      hand: Vector3(.0, .36, .27),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.58, .98, .14),
      knee: Vector3(-.7, .7, .25),
      toes: 135,
    ),
    end: Pose(
      hip: Vector2(0, .4),
      lean: -50,
      hand: Vector3(.0, .36, .27),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.37, .77, .14),
      knee: Vector3(-.7, .7, .25),
      toes: 135,
    ),
    out: 'Lower',
    back: 'Press',
    yaw: 30,
    mat: (-.5, 1.15),
    gear: (stage, body) {
      final foot = body.legs.first.tip;
      final plate = Vector3(foot.x + .02, foot.y + .13, 0);
      stage
        ..box(Vector3(-.12, .13, 0), Vector3(.5, .26, .3), Tone.frame)
        ..box(Vector3(.02, .28, 0), Vector3(.34, .07, .34), Tone.pad)
        ..backrest(body, .76)
        ..box(
          plate,
          Vector3(.05, .42, .5),
          Tone.steel,
          angle: 45,
          behind: false,
        );
      for (final side in [1.0, -1.0]) {
        stage
          ..rod(
            Vector3(.05, .2, .31 * side),
            Vector3(1, 1.15, .31 * side),
            radius: .025,
            tone: Tone.frame,
          )
          ..box(
            Vector3(1, .57, .31 * side),
            Vector3(.06, 1.14, .06),
            Tone.frame,
            behind: false,
          )
          ..disc(plate + Vector3(.06, -.02, .36 * side), .17, .05);
      }
    },
  ),
  'Standing_Calf_Raises': Motion(
    start: Pose(
      hip: Vector2(0, .96),
      lean: 0,
      hand: Vector3(.2, 1.5, .17),
      elbow: Vector3(.3, -1, .4),
      ankle: Vector3(0, .13, .1),
      toes: 10,
    ),
    end: Pose(
      hip: Vector2(.04, 1.084),
      lean: 0,
      hand: Vector3(.24, 1.624, .17),
      elbow: Vector3(.3, -1, .4),
      ankle: Vector3(.04, .25, .1),
      toes: -45,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 55,
    mat: (-.25, .8),
    gear: (stage, body) {
      final shoulder = body.at(0, 0, 0);
      stage
        ..box(Vector3(.2, .04, 0), Vector3(.24, .08, .5), Tone.frame)
        ..box(
          Vector3(.62, .95, 0),
          Vector3(.1, 1.9, .16),
          Tone.frame,
          behind: stage.depthOf(Vector3(1, 0, 0)) < 0,
        )
        ..box(
          Vector3(.4, shoulder.y + .13, 0),
          Vector3(.4, .06, .1),
          Tone.frame,
          behind: false,
        );
      for (final side in [1.0, -1.0]) {
        stage.box(
          Vector3(shoulder.x + .06, shoulder.y + .115, .16 * side),
          Vector3(.32, .07, .13),
          Tone.pad,
          behind: false,
        );
      }
    },
  ),
};
