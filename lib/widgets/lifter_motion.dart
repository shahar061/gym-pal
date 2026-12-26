import 'package:vector_math/vector_math_64.dart';

import 'lifter_body.dart';
import 'lifter_stage.dart';

/// One exercise as a move between two poses, with the gear around it.
class Motion {
  const Motion({
    required this.start,
    required this.end,
    this.steps = const [],
    this.handVia,
    this.ankleVia,
    required this.out,
    required this.back,
    this.liftsFirst = false,
    this.yaw = -50,
    this.mat = (-.45, .45),
    this.matWidth = .7,
    required this.gear,
  });

  final Pose start;
  final Pose end;

  /// The poses to pass through on the way, evenly spread.
  final List<Pose> steps;

  /// Where the right hand is halfway, when it moves in an arc.
  final Vector3? handVia;

  /// The same for the right ankle.
  final Vector3? ankleVia;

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
  final double matWidth;

  final void Function(Stage stage, Body body) gear;

  /// How long one rep takes. There is more to follow in more steps.
  Duration get duration =>
      Duration(milliseconds: steps.isEmpty ? 3400 : 4000 + 400 * steps.length);

  /// Where the lifter is at [t], from 0 to 1 through one rep.
  ({double reach, double work, String cue}) at(double t) {
    // Lifting is quicker than lowering, with a short stop at both ends.
    final (turn, hold, home) = switch ((liftsFirst, steps.isEmpty)) {
      (true, true) => (.28, .38, .86),
      (true, false) => (.46, .53, .97),
      (false, true) => (.5, .56, .84),
      (false, false) => (.46, .52, .94),
    };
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

  Body body(double reach) =>
      Body([start, ...steps, end], reach, handVia: handVia, ankleVia: ankleVia);

  static double _ease(double t) => t * t * (3 - 2 * t);
}
