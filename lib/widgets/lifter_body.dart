import 'dart:math' as math;

import 'package:vector_math/vector_math_64.dart';

/// How a lifter holds themself, in metres: x is forward, y up and z to the
/// right. Both sides do the same, so this gives the right arm and leg only.
class Pose {
  const Pose({
    required this.hip,
    required this.lean,
    required this.hand,
    required this.elbow,
    required this.ankle,
    this.knee,
    this.toes = 0,
  });

  final Vector2 hip;

  /// Degrees the torso leans forward from upright. -90 is lying on the back.
  final double lean;

  final Vector3 hand;

  /// The direction the elbow points in.
  final Vector3 elbow;

  final Vector3 ankle;

  /// The direction the knee points in. Forward if null.
  final Vector3? knee;

  /// Degrees the toes point up from level.
  final double toes;
}

/// Two bones and the joint between them.
class Limb {
  Limb(this.root, Vector3 target, Vector3 pole, this.upper, this.lower) {
    final reach = target - root;
    final length = reach.length.clamp(.05, upper + lower - .001);
    final along = reach.normalized();
    tip = root + along * length;
    bend = (pole - along * pole.dot(along)).normalized();
    final before =
        (upper * upper - lower * lower + length * length) / (2 * length);
    joint =
        root +
        along * before +
        bend * math.sqrt(math.max(0, upper * upper - before * before));
  }

  final Vector3 root;
  final double upper;
  final double lower;
  late final Vector3 tip;

  /// The elbow or knee.
  late final Vector3 joint;

  /// The direction the joint points in, straight out from the limb.
  late final Vector3 bend;
}

/// The joints of a lifter somewhere between two poses.
class Body {
  Body(Pose a, Pose b, double t, {Vector3? handVia}) {
    double mix(double x, double y) => x + (y - x) * t;
    Vector3 mix3(Vector3 x, Vector3 y) => x + (y - x) * t;
    final lean = radians(mix(a.lean, b.lean));
    hip = Vector3(mix(a.hip.x, b.hip.x), mix(a.hip.y, b.hip.y), 0);
    up = Vector3(math.sin(lean), math.cos(lean), 0);
    front = Vector3(up.y, -up.x, 0);
    shoulders = hip + up * torso;
    final hand = handVia == null
        ? mix3(a.hand, b.hand)
        // Passes through handVia halfway.
        : a.hand * ((1 - t) * (1 - 2 * t)) +
              handVia * (4 * t * (1 - t)) +
              b.hand * (t * (2 * t - 1));
    final elbow = mix3(a.elbow, b.elbow);
    final ankle = mix3(a.ankle, b.ankle);
    final forward = Vector3(1, 0, .25);
    final knee = mix3(a.knee ?? forward, b.knee ?? forward);
    final toes = radians(mix(a.toes, b.toes));
    this.toes = Vector3(math.cos(toes), math.sin(toes), 0);
    for (final side in [1.0, -1.0]) {
      Vector3 flip(Vector3 v) => Vector3(v.x, v.y, v.z * side);
      arms.add(
        Limb(
          at(0, .03, .19 * side),
          flip(hand),
          flip(elbow),
          upperArm,
          forearm,
        ),
      );
      legs.add(
        Limb(
          hip + Vector3(0, 0, .09 * side),
          flip(ankle),
          flip(knee),
          thigh,
          shin,
        ),
      );
    }
  }

  static const torso = .5;
  static const upperArm = .28;
  static const forearm = .27;
  static const thigh = .43;
  static const shin = .43;

  late final Vector3 hip;
  late final Vector3 shoulders;

  /// From the hips to the shoulders.
  late final Vector3 up;

  /// Out of the chest.
  late final Vector3 front;

  /// From the ankles to the toes.
  late final Vector3 toes;

  /// Right, then left.
  final arms = <Limb>[];
  final legs = <Limb>[];

  /// A point on the torso: [down] from the shoulders, [out] of the chest and
  /// [side] to the right.
  Vector3 at(double down, double out, double side) =>
      shoulders - up * down + front * out + Vector3(0, 0, side);

  Vector3 get rightHand => arms.first.tip;
}
