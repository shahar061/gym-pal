import 'package:vector_math/vector_math_64.dart';

import '../lifter_body.dart';
import '../lifter_motion.dart';
import '../lifter_stage.dart';
import 'gear.dart';

final legsMotions = {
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
  'Barbell_Deadlift': Motion(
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
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Front_Squat_Clean_Grip': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 2,
      hand: Vector3(-.01, .15, .24),
      elbow: Vector3(.2, 1, 0),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.23, .47),
      lean: 22,
      hand: Vector3(-.01, .15, .24),
      elbow: Vector3(.2, 1, 0),
      ankle: Vector3(0, .09, .17),
      knee: Vector3(1, 0, .35),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    gear: (stage, body) => stage.barbell(body.at(-.01, .13, 0)),
  ),
  'Goblet_Squat': Motion(
    start: Pose(
      hip: Vector2(0, .92),
      lean: 2,
      hand: Vector3(.12, .2, .06),
      elbow: Vector3(1, .2, .3),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(-.22, .45),
      lean: 20,
      hand: Vector3(.12, .2, .06),
      elbow: Vector3(1, .2, .3),
      ankle: Vector3(0, .09, .2),
      knee: Vector3(1, 0, .45),
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Stand up',
    gear: (stage, body) => stage.kettlebell(body.at(.12, .2, 0)),
  ),
  'Hack_Squat': Motion(
    start: Pose(
      hip: Vector2(-.07, .927),
      lean: -30,
      hand: Vector3(.03, .17, .25),
      elbow: Vector3(1, .2, .3),
      ankle: Vector3(.35, .2, .15),
      knee: Vector3(1, .6, .2),
      toes: 30,
      handsHeld: true,
    ),
    end: Pose(
      hip: Vector2(.12, .6),
      lean: -30,
      hand: Vector3(.03, .17, .25),
      elbow: Vector3(1, .2, .3),
      ankle: Vector3(.35, .2, .15),
      knee: Vector3(1, .6, .2),
      toes: 30,
      handsHeld: true,
    ),
    out: 'Lower',
    back: 'Press',
    yaw: -45,
    mat: (-.75, .85),
    matWidth: 0.8,
    gear: (stage, body) {
      stage
        ..backrest(body, .78)
        ..box(Vector3(-.6, .72, 0), Vector3(.08, 1.44, .5), Tone.frame)
        ..box(
          Vector3(.46, .12, 0),
          Vector3(.5, .06, .56),
          Tone.frame,
          angle: 30,
        );
      for (final side in [1.0, -1.0]) {
        stage
          ..rod(
            Vector3(.21, .05, .25 * side),
            Vector3(-.59, 1.43, .25 * side),
            radius: .025,
            tone: Tone.frame,
          )
          ..box(
            body.at(-.1, .02, .16 * side),
            Vector3(.07, .24, .11),
            Tone.pad,
            angle: 120,
            behind: false,
          )
          ..disc(body.at(.3, -.2, .36 * side), .17, .05);
      }
    },
  ),
  'Sumo_Deadlift': Motion(
    start: Pose(
      hip: Vector2(-.25, .47),
      lean: 58,
      hand: Vector3(.08, .2, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(.6, 0, 1),
    ),
    end: Pose(
      hip: Vector2(0, .89),
      lean: 0,
      hand: Vector3(.11, .86, .14),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .36),
      knee: Vector3(.6, 0, 1),
    ),
    handVia: Vector3(.16, .53, .14),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    mat: (-.5, .5),
    matWidth: 1,
    gear: (stage, body) => stage.barbell(body.rightHand),
  ),
  'Dumbbell_Lunges': Motion(
    start: Pose(
      hip: Vector2(0, .94),
      lean: 3,
      hand: Vector3(.06, .91, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(0, .09, .12),
      left: Side(ankle: Vector3(0, .09, -.1), toes: 0),
    ),
    end: Pose(
      hip: Vector2(.1, .52),
      lean: 3,
      hand: Vector3(.16, .49, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.45, .09, .1),
      left: Side(ankle: Vector3(-.42, .16, -.1), toes: -60),
    ),
    ankleVia: Vector3(.25, .17, .1),
    out: 'Step and lower',
    back: 'Push back',
    yaw: -30,
    mat: (-.65, .75),
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Split_Squat_with_Dumbbells': Motion(
    start: Pose(
      hip: Vector2(.03, .84),
      lean: 3,
      hand: Vector3(.1, .81, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.4, .09, .1),
      left: Side(ankle: Vector3(-.46, .16, -.1), toes: -60),
    ),
    end: Pose(
      hip: Vector2(.06, .5),
      lean: 3,
      hand: Vector3(.12, .47, .28),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.4, .09, .1),
      left: Side(ankle: Vector3(-.46, .16, -.1), toes: -60),
    ),
    out: 'Lower',
    back: 'Stand up',
    yaw: -30,
    mat: (-.65, .75),
    gear: (stage, body) => stage.dumbbells(body, Vector3(1, 0, 0)),
  ),
  'Leg_Extensions': Motion(
    start: Pose(
      hip: Vector2(0, .6),
      lean: -12,
      hand: Vector3(0, .58, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.37, .175, .1),
      knee: Vector3(.5, 1, 0),
      toes: 0,
    ),
    end: Pose(
      hip: Vector2(0, .6),
      lean: -12,
      hand: Vector3(0, .58, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.855, .65, .1),
      knee: Vector3(.5, 1, 0),
      toes: 85,
    ),
    ankleVia: Vector3(.734, .3, .1),
    out: 'Extend',
    back: 'Lower',
    liftsFirst: true,
    yaw: -35,
    mat: (-.4, 1),
    gear: (stage, body) {
      stage
        ..box(Vector3(.1, .22, 0), Vector3(.12, .44, .24), Tone.frame)
        ..box(Vector3(.1, .465, 0), Vector3(.46, .07, .34), Tone.pad)
        ..backrest(body, .66);
      final ankle = body.legs.first.tip;
      final knee = body.legs.first.joint;
      final roll = Vector3(ankle.x, ankle.y, 0) + body.toes * .085;
      stage
        ..rod(
          roll - Vector3(0, 0, .28),
          roll + Vector3(0, 0, .28),
          radius: .04,
          tone: Tone.pad,
        )
        ..rod(
          Vector3(knee.x, knee.y, .28),
          roll + Vector3(0, 0, .28),
          radius: .02,
          tone: Tone.frame,
        );
    },
  ),
  'Seated_Leg_Curl': Motion(
    start: Pose(
      hip: Vector2(0, .6),
      lean: -12,
      hand: Vector3(0, .58, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.85, .6, .1),
      knee: Vector3(.5, 1, 0),
      toes: 80,
    ),
    end: Pose(
      hip: Vector2(0, .6),
      lean: -12,
      hand: Vector3(0, .58, .24),
      elbow: Vector3(-1, 0, .3),
      ankle: Vector3(.35, .18, .1),
      knee: Vector3(.5, 1, 0),
      toes: 0,
    ),
    ankleVia: Vector3(.72, .29, .1),
    out: 'Curl',
    back: 'Let up',
    liftsFirst: true,
    yaw: 25,
    mat: (-.4, 1),
    gear: (stage, body) {
      stage
        ..box(Vector3(.1, .22, 0), Vector3(.12, .44, .24), Tone.frame)
        ..box(Vector3(.1, .465, 0), Vector3(.46, .07, .34), Tone.pad)
        ..backrest(body, .66);
      final ankle = body.legs.first.tip;
      final knee = body.legs.first.joint;
      final roll = Vector3(ankle.x, ankle.y, 0) - body.toes * .085;
      stage
        ..rod(
          roll - Vector3(0, 0, .28),
          roll + Vector3(0, 0, .28),
          radius: .04,
          tone: Tone.pad,
        )
        ..rod(
          Vector3(knee.x, knee.y, .28),
          roll + Vector3(0, 0, .28),
          radius: .02,
          tone: Tone.frame,
        );
    },
  ),
  'Lying_Leg_Curls': Motion(
    start: Pose(
      hip: Vector2(0, .62),
      lean: 90,
      hand: Vector3(.72, .4, .24),
      elbow: Vector3(-.3, -.3, 1),
      ankle: Vector3(-.85, .62, .1),
      knee: Vector3(0, -1, 0),
      toes: 240,
    ),
    end: Pose(
      hip: Vector2(0, .62),
      lean: 90,
      hand: Vector3(.72, .4, .24),
      elbow: Vector3(-.3, -.3, 1),
      ankle: Vector3(-.35, 1.02, .1),
      knee: Vector3(0, -1, 0),
      toes: 138,
    ),
    ankleVia: Vector3(-.74, .91, .1),
    out: 'Curl',
    back: 'Lower',
    liftsFirst: true,
    yaw: 40,
    mat: (-1.05, 1),
    gear: (stage, body) {
      stage
        ..box(Vector3(-.2, .21, 0), Vector3(.1, .42, .24), Tone.frame)
        ..box(Vector3(.5, .21, 0), Vector3(.1, .42, .24), Tone.frame)
        ..box(Vector3(.14, .455, 0), Vector3(1.05, .07, .34), Tone.pad);
      final ankle = body.legs.first.tip;
      final knee = body.legs.first.joint;
      final roll = Vector3(ankle.x, ankle.y, 0) - body.toes * .085;
      stage
        ..rod(
          roll - Vector3(0, 0, .28),
          roll + Vector3(0, 0, .28),
          radius: .04,
          tone: Tone.pad,
        )
        ..rod(
          Vector3(knee.x, knee.y, .28),
          roll + Vector3(0, 0, .28),
          radius: .02,
          tone: Tone.frame,
        );
    },
  ),
  'Barbell_Hip_Thrust': Motion(
    start: Pose(
      hip: Vector2(.02, .265),
      lean: -62,
      hand: Vector3(.09, .41, .3),
      elbow: Vector3(0, -.3, 1),
      ankle: Vector3(.5, .09, .14),
      knee: Vector3(.2, 1, .1),
    ),
    end: Pose(
      hip: Vector2(.08, .5),
      lean: -90,
      hand: Vector3(.06, .66, .3),
      elbow: Vector3(0, -.3, 1),
      ankle: Vector3(.5, .09, .14),
      knee: Vector3(.2, 1, .1),
    ),
    out: 'Lift',
    back: 'Lower',
    liftsFirst: true,
    yaw: -60,
    mat: (-.75, .75),
    matWidth: 1.1,
    gear: (stage, body) {
      stage
        ..box(Vector3(-.53, .17, 0), Vector3(.26, .34, .9), Tone.frame)
        ..box(Vector3(-.53, .37, 0), Vector3(.3, .07, 1), Tone.pad)
        ..barbell(body.rightHand);
    },
  ),
  'Seated_Calf_Raise': Motion(
    start: Pose(
      hip: Vector2(0, .53),
      lean: 2,
      hand: Vector3(.36, .7, .15),
      elbow: Vector3(-.3, -.3, 1),
      ankle: Vector3(.42, .15, .1),
      knee: Vector3(0, 1, .1),
      toes: 10,
    ),
    end: Pose(
      hip: Vector2(0, .53),
      lean: 2,
      hand: Vector3(.37, .78, .15),
      elbow: Vector3(-.3, -.3, 1),
      ankle: Vector3(.443, .25, .1),
      knee: Vector3(0, 1, .1),
      toes: -35,
    ),
    out: 'Rise',
    back: 'Lower',
    liftsFirst: true,
    yaw: 25,
    mat: (-.35, 1.05),
    gear: (stage, body) {
      final knee = body.legs.first.joint;
      stage
        ..seat()
        ..box(Vector3(.6, .06, 0), Vector3(.2, .12, .4), Tone.frame)
        ..box(
          Vector3(knee.x - .04, knee.y + .1, 0),
          Vector3(.14, .08, .42),
          Tone.pad,
          behind: false,
        )
        ..rod(
          Vector3(knee.x, knee.y + .12, 0),
          Vector3(.9, .5, 0),
          radius: .025,
          tone: Tone.frame,
        )
        ..box(
          Vector3(.9, .26, 0),
          Vector3(.08, .52, .12),
          Tone.frame,
          behind: false,
        )
        ..disc(Vector3(.72, knee.y + .06, .06), .12, .04)
        ..disc(Vector3(.72, knee.y + .06, -.06), .12, .04);
    },
  ),
};
