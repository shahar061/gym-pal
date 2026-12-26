import 'dart:math' as math;

import 'package:vector_math/vector_math_64.dart';

/// How a lifter holds themself, in metres: x is forward, y up and z to the
/// right. The left side mirrors the right one, unless [left] says otherwise.
class Pose {
  const Pose({
    required this.hip,
    required this.lean,
    required this.hand,
    required this.elbow,
    required this.ankle,
    this.knee,
    this.toes = 0,
    this.shrug = 0,
    this.curl = 0,
    this.twist = 0,
    this.handsHeld = false,
    this.left,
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

  /// How far the shoulders are pulled up.
  final double shrug;

  /// Degrees the chest leans further forward than the hips.
  final double curl;

  /// Degrees the chest is turned to the right.
  final double twist;

  /// The hands move with the chest. [hand] and [elbow] are then measured from
  /// the shoulders: down, out of the chest and to the right.
  final bool handsHeld;

  final Side? left;
}

/// What the left side does differently.
class Side {
  const Side({this.hand, this.elbow, this.ankle, this.knee, this.toes});

  final Vector3? hand;
  final Vector3? elbow;
  final Vector3? ankle;
  final Vector3? knee;
  final double? toes;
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
  Body(Pose a, Pose b, double t, {Vector3? handVia, Vector3? ankleVia}) {
    double mix(double x, double y) => x + (y - x) * t;
    Vector3 mix3(Vector3 x, Vector3 y) => x + (y - x) * t;

    /// Passes through [via] halfway.
    Vector3 arc(Vector3 x, Vector3? via, Vector3 y) => via == null
        ? mix3(x, y)
        : x * ((1 - t) * (1 - 2 * t)) +
              via * (4 * t * (1 - t)) +
              y * (t * (2 * t - 1));
    Vector3 lean(double degrees) =>
        Vector3(math.sin(radians(degrees)), math.cos(radians(degrees)), 0);

    hip = Vector3(mix(a.hip.x, b.hip.x), mix(a.hip.y, b.hip.y), 0);
    final angle = leanDegrees = mix(a.lean, b.lean);
    up = lean(angle);
    front = Vector3(up.y, -up.x, 0);
    chestUp = lean(angle + mix(a.curl, b.curl));
    final ahead = Vector3(chestUp.y, -chestUp.x, 0);
    final twist = radians(mix(a.twist, b.twist));
    final right = Vector3(0, 0, 1);
    chestFront = ahead * math.cos(twist) + right * math.sin(twist);
    chestRight = right * math.cos(twist) - ahead * math.sin(twist);
    waist = hip + up * (torso - _bend);
    shoulders = waist + chestUp * _bend;

    final forward = Vector3(1, 0, .25);
    final shrug = chestUp * mix(a.shrug, b.shrug);
    for (final side in [1.0, -1.0]) {
      final (l, m) = side < 0 ? (a.left, b.left) : (null, null);
      Vector3 flip(Vector3 v) => Vector3(v.x, v.y, v.z * side);

      final hand = l?.hand != null
          ? mix3(l!.hand!, m!.hand!)
          : flip(arc(a.hand, handVia, b.hand));
      final elbow = l?.elbow != null
          ? mix3(l!.elbow!, m!.elbow!)
          : flip(mix3(a.elbow, b.elbow));
      arms.add(
        Limb(
          at(0, .03, .19 * side) + shrug,
          a.handsHeld ? at(hand.x, hand.y, hand.z) : hand,
          a.handsHeld
              ? chestFront * elbow.y - chestUp * elbow.x + chestRight * elbow.z
              : elbow,
          upperArm,
          forearm,
        ),
      );

      legs.add(
        Limb(
          hip + Vector3(0, 0, .09 * side),
          l?.ankle != null
              ? mix3(l!.ankle!, m!.ankle!)
              : flip(arc(a.ankle, ankleVia, b.ankle)),
          l?.knee != null
              ? mix3(l!.knee!, m!.knee!)
              : flip(mix3(a.knee ?? forward, b.knee ?? forward)),
          thigh,
          shin,
        ),
      );
      final toes = radians(mix(l?.toes ?? a.toes, m?.toes ?? b.toes));
      feet.add(Vector3(math.cos(toes), math.sin(toes), 0));
    }
  }

  static const torso = .5;
  static const upperArm = .28;
  static const forearm = .27;
  static const thigh = .43;
  static const shin = .43;

  /// How far below the shoulders the back bends.
  static const _bend = .25;

  late final Vector3 hip;
  late final double leanDegrees;
  late final Vector3 waist;
  late final Vector3 shoulders;

  /// From the hips to the waist, and out of the belly.
  late final Vector3 up;
  late final Vector3 front;

  /// From the waist to the shoulders, and out of the chest.
  late final Vector3 chestUp;
  late final Vector3 chestFront;
  late final Vector3 chestRight;

  /// Right, then left.
  final arms = <Limb>[];
  final legs = <Limb>[];

  /// From each ankle to its toes, right then left.
  final feet = <Vector3>[];

  Vector3 get toes => feet.first;

  /// A point on the torso: [down] from the shoulders, [out] of the chest and
  /// [side] to the right.
  Vector3 at(double down, double out, double side) =>
      (down <= _bend
          ? shoulders - chestUp * down
          : waist - up * (down - _bend)) +
      outward(down, out, side);

  /// The part of [at] that points away from the spine.
  Vector3 outward(double down, double out, double side) => down <= _bend
      ? chestFront * out + chestRight * side
      : front * out + Vector3(0, 0, side);

  Vector3 get rightHand => arms.first.tip;

  /// Halfway between the hands.
  Vector3 get hands => (arms.first.tip + arms.last.tip) * .5;
}
