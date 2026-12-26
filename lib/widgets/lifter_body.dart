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
    this.tilt = 0,
    this.roll = 0,
    this.aside = 0,
    this.nod = 0,
    this.wrist,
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

  /// Degrees the chest leans to the right.
  final double tilt;

  /// Degrees the whole lifter is turned to the right around their own spine.
  final double roll;

  /// How far the hips are to the right of the middle.
  final double aside;

  /// Degrees the head is bent forward.
  final double nod;

  /// Degrees the hands bend up from the forearms. The hands are only drawn
  /// when this is set.
  final double? wrist;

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
  Body(List<Pose> poses, this.reach, {Vector3? handVia, Vector3? ankleVia}) {
    final t = reach;
    final (a, b) = (poses.first, poses.last);
    final weights = _weights(poses.length, t);
    double mix(double Function(Pose) get) {
      var sum = 0.0;
      for (final (i, pose) in poses.indexed) {
        sum += get(pose) * weights[i];
      }
      return sum;
    }

    Vector3 mix3(Vector3 Function(Pose) get) {
      final sum = Vector3.zero();
      for (final (i, pose) in poses.indexed) {
        sum.addScaled(get(pose), weights[i]);
      }
      return sum;
    }

    /// Passes through [via] halfway.
    Vector3 arc(Vector3 x, Vector3 via, Vector3 y) =>
        x * ((1 - t) * (1 - 2 * t)) +
        via * (4 * t * (1 - t)) +
        y * (t * (2 * t - 1));
    Vector3 lean(double degrees) =>
        Vector3(math.sin(radians(degrees)), math.cos(radians(degrees)), 0);

    hip = Vector3(
      mix((p) => p.hip.x),
      mix((p) => p.hip.y),
      mix((p) => p.aside),
    );
    leanDegrees = mix((p) => p.lean);
    up = lean(leanDegrees);
    final ahead = Vector3(up.y, -up.x, 0);
    final aside = Vector3(0, 0, 1);
    final roll = radians(mix((p) => p.roll));
    front = ahead * math.cos(roll) + aside * math.sin(roll);
    right = aside * math.cos(roll) - ahead * math.sin(roll);

    // The chest bends forward, then to the side, then turns.
    final curl = radians(mix((p) => p.curl));
    final tilt = radians(mix((p) => p.tilt));
    final twist = radians(mix((p) => p.twist));
    final bent = up * math.cos(curl) + front * math.sin(curl);
    final out = front * math.cos(curl) - up * math.sin(curl);
    chestUp = bent * math.cos(tilt) + right * math.sin(tilt);
    final across = right * math.cos(tilt) - bent * math.sin(tilt);
    chestFront = out * math.cos(twist) + across * math.sin(twist);
    chestRight = across * math.cos(twist) - out * math.sin(twist);
    waist = hip + up * (torso - _bend);
    shoulders = waist + chestUp * _bend;
    final nod = radians(mix((p) => p.nod));
    headUp = chestUp * math.cos(nod) + chestFront * math.sin(nod);

    final forward = Vector3(1, 0, .25);
    final shrug = chestUp * mix((p) => p.shrug);
    final wrist = a.wrist == null ? null : radians(mix((p) => p.wrist!));
    for (final side in [1.0, -1.0]) {
      Side? own(Pose p) => side < 0 ? p.left : null;
      Vector3 flip(Vector3 v) => Vector3(v.x, v.y, v.z * side);

      final hand = handVia != null && own(a)?.hand == null
          ? flip(arc(a.hand, handVia, b.hand))
          : mix3((p) => own(p)?.hand ?? flip(p.hand));
      final elbow = mix3((p) => own(p)?.elbow ?? flip(p.elbow));
      final arm = Limb(
        at(0, .03, .19 * side) + shrug,
        a.handsHeld ? at(hand.x, hand.y, hand.z) : hand,
        a.handsHeld
            ? chestFront * elbow.y - chestUp * elbow.x + chestRight * elbow.z
            : elbow,
        upperArm,
        forearm,
      );
      arms.add(arm);
      if (wrist != null) {
        final along = (arm.tip - arm.joint).normalized();
        palms.add(
          arm.tip +
              (along * math.cos(wrist) +
                      Vector3(-along.y, along.x, 0) * math.sin(wrist)) *
                  .08,
        );
      }

      legs.add(
        Limb(
          hip + right * (.09 * side),
          ankleVia != null && own(a)?.ankle == null
              ? flip(arc(a.ankle, ankleVia, b.ankle))
              : mix3((p) => own(p)?.ankle ?? flip(p.ankle)),
          mix3((p) => own(p)?.knee ?? flip(p.knee ?? forward)),
          thigh,
          shin,
        ),
      );
      final toes = radians(mix((p) => own(p)?.toes ?? p.toes));
      Vector3 turned(Vector3 v) =>
          up * v.dot(up) + front * v.dot(ahead) + right * v.z;
      feet.add(turned(Vector3(math.cos(toes), math.sin(toes), 0)));
      soles.add(turned(Vector3(math.sin(toes), -math.cos(toes), 0)));
    }
  }

  /// How much each of [count] poses counts at [t], for a smooth way past them.
  static List<double> _weights(int count, double t) {
    if (count == 2) return [1 - t, t];
    if (count == 3) {
      return [(1 - t) * (1 - 2 * t), 4 * t * (1 - t), t * (2 * t - 1)];
    }
    final last = count - 1;
    final from = math.min((t * last).floor(), last - 1);
    final u = t * last - from;
    final weights = List.filled(count, 0.0);
    void add(int i, double weight) {
      // Past the ends the way goes straight on.
      if (i < 0) {
        weights[0] += 2 * weight;
        weights[1] -= weight;
      } else if (i > last) {
        weights[last] += 2 * weight;
        weights[last - 1] -= weight;
      } else {
        weights[i] += weight;
      }
    }

    add(from - 1, (-u + 2 * u * u - u * u * u) / 2);
    add(from, (2 - 5 * u * u + 3 * u * u * u) / 2);
    add(from + 1, (u + 4 * u * u - 3 * u * u * u) / 2);
    add(from + 2, (-u * u + u * u * u) / 2);
    return weights;
  }

  static const torso = .5;
  static const upperArm = .28;
  static const forearm = .27;
  static const thigh = .43;
  static const shin = .43;

  /// How far below the shoulders the back bends.
  static const _bend = .25;

  /// How far from the first pose to the last, from 0 to 1.
  final double reach;

  late final Vector3 hip;
  late final double leanDegrees;
  late final Vector3 waist;
  late final Vector3 shoulders;

  /// From the hips to the waist, out of the belly and to the right.
  late final Vector3 up;
  late final Vector3 front;
  late final Vector3 right;

  /// From the waist to the shoulders, and out of the chest.
  late final Vector3 chestUp;
  late final Vector3 chestFront;
  late final Vector3 chestRight;

  late final Vector3 headUp;

  /// Right, then left.
  final arms = <Limb>[];
  final legs = <Limb>[];

  /// From each ankle to its toes, right then left.
  final feet = <Vector3>[];

  /// From each ankle to the sole under it.
  final soles = <Vector3>[];

  /// What each hand holds, if the wrists bend.
  final palms = <Vector3>[];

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
      : front * out + right * side;

  Vector3 get rightHand => arms.first.tip;

  /// Halfway between the hands.
  Vector3 get hands => (arms.first.tip + arms.last.tip) * .5;
}
