import 'dart:math' as math;
import 'dart:ui';

import 'package:vector_math/vector_math_64.dart' hide Colors;

import '../models/exercise.dart';
import '../theme/gym_theme.dart';
import 'lifter_body.dart';

/// What something is made of.
enum Tone {
  skin,
  muscle,
  shorts,
  shoes,
  frame,
  pad,
  steel,
  plate,
  plateFace,
  mat,
}

/// The colors of the lifter and the gear.
class LifterColors {
  const LifterColors._({
    required this.main,
    required this.mainRest,
    required this.helping,
    required this.helpingRest,
    required this.shadow,
    required this.tones,
  });

  /// On a white card, with the working muscles in [color].
  factory LifterColors.onWhite(Color color) {
    Color tint(double by) => Color.lerp(color, GymColors.white, by)!;
    return LifterColors._(
      main: color,
      mainRest: tint(.4),
      helping: tint(.5),
      helpingRest: tint(.7),
      shadow: GymColors.ink,
      tones: {
        Tone.skin: const Color(0xFFCFD6DD),
        Tone.muscle: const Color(0xFFBBC3CC),
        // Dark shorts would hide dark muscles.
        Tone.shorts: color == GymColors.ink
            ? const Color(0xFFAAB2BC)
            : GymColors.muted,
        Tone.shoes: const Color(0xFF3A3C43),
        Tone.frame: const Color(0xFF8A919C),
        Tone.pad: const Color(0xFF3A3C43),
        Tone.steel: const Color(0xFF8A919C),
        Tone.plate: const Color(0xFF33353C),
        Tone.plateFace: const Color(0xFF4A4D56),
        Tone.mat: const Color(0xFFE2E6EB),
      },
    );
  }

  /// On a background of [color], with the working muscles in its text color.
  factory LifterColors.onColor(PlateColor color) {
    Color shade(double by) => Color.lerp(color.fill, GymColors.ink, by)!;
    Color light(double by) => Color.lerp(shade(.2), color.onFill, by)!;
    return LifterColors._(
      main: color.onFill,
      mainRest: light(.75),
      helping: light(.6),
      helpingRest: light(.4),
      shadow: GymColors.ink,
      tones: {
        Tone.skin: shade(.28),
        Tone.muscle: shade(.38),
        Tone.shorts: shade(.6),
        Tone.shoes: shade(.75),
        Tone.frame: shade(.5),
        Tone.pad: shade(.7),
        Tone.steel: Color.lerp(color.fill, GymColors.white, .55)!,
        Tone.plate: GymColors.ink,
        Tone.plateFace: const Color(0xFF33353C),
        Tone.mat: shade(.1),
      },
    );
  }

  final Color main;
  final Color mainRest;
  final Color helping;
  final Color helpingRest;
  final Color shadow;
  final Map<Tone, Color> tones;

  Color darker(Color color, double by) => Color.lerp(color, shadow, by)!;
}

typedef Ball = (Vector3 center, double radius);

/// Collects solid shapes, then paints them from the farthest to the nearest.
class Stage {
  Stage({required double yaw, required this.colors})
    : _cosYaw = math.cos(radians(yaw)),
      _sinYaw = math.sin(radians(yaw));

  static final _cosTilt = math.cos(.36);
  static final _sinTilt = math.sin(.36);
  static final _rim = [
    for (var i = 0; i < 20; i++)
      Offset(math.cos(i * math.pi / 10), math.sin(i * math.pi / 10)),
  ];

  /// Painted before everything else.
  static const _behind = -10.0;

  final LifterColors colors;
  final double _cosYaw;
  final double _sinYaw;
  final _parts = <({double depth, List<(List<Offset>, Color)> faces})>[];

  /// Turned to the viewer: x is right, y down and z towards them.
  Vector3 _see(Vector3 v) {
    final z = v.z * _cosYaw - v.x * _sinYaw;
    return Vector3(
      v.x * _cosYaw + v.z * _sinYaw,
      -(v.y * _cosTilt - z * _sinTilt),
      z * _cosTilt + v.y * _sinTilt,
    );
  }

  double depthOf(Vector3 v) => _see(v).z;

  static Offset _flat(Vector3 v) => Offset(v.x, v.y);

  /// The hull around a few balls, with a lighter top.
  void balls(List<Ball> balls, Color color, {double? depth, double shade = 1}) {
    final seen = [for (final (center, r) in balls) (_see(center), r)];
    List<Offset> outline(double size, Offset shift) => _hull([
      for (final (center, r) in seen)
        for (final p in _rim) _flat(center) + shift * r + p * (r * size),
    ]);
    _parts.add((
      depth: depth ?? seen.fold(0.0, (sum, b) => sum + b.$1.z) / seen.length,
      faces: [
        (outline(1, Offset.zero), colors.darker(color, .2 * shade)),
        (outline(.8, const Offset(-.1, -.17)), color),
      ],
    ));
  }

  void toned(List<Ball> balls, Tone tone, {double? depth}) =>
      this.balls(balls, colors.tones[tone]!, depth: depth);

  /// A box around [center], turned by [angle] degrees seen from the right side.
  void box(
    Vector3 center,
    Vector3 size,
    Tone tone, {
    double angle = 0,
    bool behind = true,
    double? depth,
  }) {
    final a = radians(angle);
    final axes = [
      Vector3(math.cos(a), math.sin(a), 0) * (size.x / 2),
      Vector3(-math.sin(a), math.cos(a), 0) * (size.y / 2),
      Vector3(0, 0, size.z / 2),
    ];
    final color = colors.tones[tone]!;
    final faces = <(List<Offset>, Color)>[];
    for (var i = 0; i < 3; i++) {
      final facing = depthOf(axes[i]) >= 0 ? 1.0 : -1.0;
      final middle = center + axes[i] * facing;
      final (u, v) = (axes[(i + 1) % 3], axes[(i + 2) % 3]);
      final upward = axes[i].normalized().y * facing;
      faces.add((
        [
          for (final corner in [u + v, u - v, -u - v, v - u])
            _flat(_see(middle + corner)),
        ],
        colors.darker(color, upward > .5 ? 0 : (i == 2 ? .22 : .36)),
      ));
    }
    _parts.add((
      // Among themselves the things behind the lifter still overlap rightly.
      depth: depth ?? depthOf(center) + (behind ? _behind : 0),
      faces: faces,
    ));
  }

  void mat(double from, double to, double width) => box(
    Vector3((from + to) / 2, -.01, 0),
    Vector3(to - from, .02, width),
    Tone.mat,
    depth: _behind * 2,
  );

  /// A round plate across the z axis, or along [axis].
  void disc(
    Vector3 center,
    double radius,
    double width, {
    Vector3? axis,
    double lift = 0,
  }) {
    final along = (axis ?? Vector3(0, 0, 1)).normalized();
    final u = (along.y.abs() < .9 ? Vector3(0, 1, 0) : Vector3(1, 0, 0)).cross(
      along,
    )..normalize();
    final v = along.cross(u);
    List<Offset> ring(Vector3 middle, double r) => [
      for (final p in _rim)
        _flat(_see(middle + u * (p.dx * r) + v * (p.dy * r))),
    ];
    final near =
        center + along * (depthOf(along) >= 0 ? width / 2 : -width / 2);
    final far = center * 2 - near;
    final plate = colors.tones[Tone.plate]!;
    final face = colors.tones[Tone.plateFace]!;
    _parts.add((
      depth: depthOf(center) + lift,
      faces: [
        (
          _hull([...ring(near, radius), ...ring(far, radius)]),
          colors.darker(plate, .55),
        ),
        (ring(near, radius), plate),
        (ring(near, radius * .72), face),
        (ring(near, radius * .3), plate),
      ],
    ));
  }

  void rod(
    Vector3 from,
    Vector3 to, {
    double radius = .012,
    Tone tone = Tone.steel,
  }) {
    // In pieces, so that each one goes behind or in front of what it passes.
    const pieces = 3;
    for (var i = 0; i < pieces; i++) {
      toned([
        (from + (to - from) * (i / pieces), radius),
        (from + (to - from) * ((i + 1) / pieces), radius),
      ], tone);
    }
  }

  /// A loaded bar through [center], [half] as long to each side.
  void barbell(
    Vector3 center, {
    double half = .86,
    double plate = .2,
    double radius = .012,
  }) {
    final middle = Vector3(center.x, center.y, 0);
    rod(
      middle - Vector3(0, 0, half),
      middle + Vector3(0, 0, half),
      radius: radius,
    );
    for (final side in [1.0, -1.0]) {
      final out = depthOf(Vector3(0, 0, side)) >= 0 ? .03 : -.03;
      final inner = half - .24;
      disc(middle + Vector3(0, 0, inner * side), plate, .04);
      disc(
        middle + Vector3(0, 0, (inner + .05) * side),
        plate * .75,
        .04,
        lift: out,
      );
    }
  }

  /// One in each hand, or in the right hand only. Without an [axis] they are
  /// held like a hammer.
  void dumbbells(Body body, [Vector3? axis, bool left = true]) {
    for (final arm in left ? body.arms : body.arms.take(1)) {
      final hand = arm.tip;
      final along =
          axis ?? ((hand - arm.joint).cross(Vector3(0, 0, 1))..normalize());
      dumbbell(hand, along);
    }
  }

  void dumbbell(Vector3 center, Vector3 along) {
    toned([
      (center - along * .1, .014),
      (center + along * .1, .014),
    ], Tone.steel);
    for (final side in [1.0, -1.0]) {
      disc(center + along * (.11 * side), .065, .07, axis: along);
    }
  }

  /// A pad against the lifter's back.
  void backrest(Body body, double length) {
    final angle = degrees(math.atan2(body.up.y, body.up.x));
    final center = body.hip + body.up * (length / 2) - body.front * .135;
    box(
      center,
      Vector3(length, .06, .3),
      Tone.pad,
      angle: angle,
      // Hides the lifter when seen from the back.
      depth: depthOf(body.front) >= 0
          ? _behind + 1
          : depthOf(body.at(.2, 0, 0)) + .12,
    );
  }

  /// A cable from a tower at [x], in front of the lifter or behind them, to
  /// each of [ends]. [arm] carries the pulley out over the lifter.
  void cable(
    double x,
    double height,
    List<Vector3> ends, {
    double arm = 0,
    double tall = 2.12,
  }) {
    final way = x.sign;
    final behind = depthOf(Vector3(way, 0, 0)) < 0;
    box(
      Vector3(x + .1 * way, tall / 2, 0),
      Vector3(.12, tall, .3),
      Tone.frame,
      behind: behind,
    );
    if (arm > 0) {
      box(
        Vector3(x + (.1 - arm / 2) * way, height + .06, 0),
        Vector3(arm + .1, .07, .08),
        Tone.frame,
        behind: false,
      );
    }
    final pulley = Vector3(x + (.04 - arm) * way, height, 0);
    disc(pulley, .045, .03);
    for (final end in ends) {
      rod(pulley, end, radius: .006);
    }
  }

  void lifter(Body body, Map<BodyMuscle, Color> working) {
    Color muscle(BodyMuscle m, [Tone rest = Tone.muscle]) =>
        working[m] ?? colors.tones[rest]!;
    final trunk = depthOf(body.at(.25, 0, 0));

    Ball on(double down, double out, double side, double r) =>
        (body.at(down, out, side), r);
    final neck = body.at(-.04, .005, 0);
    toned([(neck + body.headUp * .22 + body.chestFront * .01, .1)], Tone.skin);
    toned([(neck + body.headUp * .11, .055), (neck, .06)], Tone.skin);
    // Chest and belly apart, because the back can bend between them.
    for (final spots in const [
      [(0.0, .12, .09), (.2, .1, .1), (.25, .096, .098)],
      [(.25, .096, .098), (.4, .075, .085)],
    ]) {
      toned(
        [
          for (final side in [1.0, -1.0])
            for (final (down, z, r) in spots) on(down, 0, z * side, r),
        ],
        Tone.skin,
        depth: trunk,
      );
    }
    toned(
      [
        for (final side in [1.0, -1.0]) ...[
          on(.4, 0, .075 * side, .088),
          on(.5, 0, .08 * side, .095),
        ],
      ],
      Tone.shorts,
      depth: trunk + .001,
    );

    /// A muscle on the torso covers it from one side and hides on the other.
    void patch(BodyMuscle m, List<(double, double, double, double)> spots) {
      for (final side in [1.0, -1.0]) {
        final (down, out, z, _) = spots.first;
        final facing = depthOf(body.outward(down, out, z * side * .4)) >= 0;
        balls(
          [for (final (down, out, z, r) in spots) on(down, out, z * side, r)],
          muscle(m),
          depth: trunk + (facing ? .004 : -.004),
          shade: .8,
        );
      }
    }

    patch(BodyMuscle.chest, const [
      (.07, .075, .045, .035),
      (.06, .07, .12, .045),
      (.17, .077, .05, .04),
      (.17, .07, .12, .035),
    ]);
    patch(BodyMuscle.abs, const [
      (.27, .066, .032, .026),
      (.38, .05, .03, .03),
    ]);
    patch(BodyMuscle.traps, const [
      (-.05, -.03, .04, .035),
      (.03, -.06, .06, .04),
    ]);
    patch(BodyMuscle.upperBack, const [
      (.05, -.065, .05, .04),
      (.06, -.055, .12, .045),
      (.16, -.072, .045, .038),
    ]);
    patch(BodyMuscle.lats, const [
      (.15, -.05, .13, .05),
      (.2, -.062, .07, .045),
      (.33, -.05, .055, .035),
    ]);
    patch(BodyMuscle.lowerBack, const [
      (.33, -.062, .03, .026),
      (.42, -.066, .032, .03),
    ]);
    if (working.containsKey(BodyMuscle.glutes)) {
      patch(BodyMuscle.glutes, const [
        (.47, -.05, .08, .065),
        (.53, -.05, .08, .07),
      ]);
    }

    Vector3 mix(Vector3 a, Vector3 b, double t) => a + (b - a) * t;

    /// A muscle on one side of a bone. [out] is the way it bulges.
    void bulge(
      BodyMuscle m,
      Vector3 from,
      Vector3 to,
      Vector3 out,
      double offset,
      List<(double, double)> spots,
    ) {
      final color = working[m];
      if (color == null) return;
      final along = (to - from).normalized();
      final side = (out - along * out.dot(along)).normalized();
      final facing = depthOf(side);
      balls(
        [for (final (t, r) in spots) (mix(from, to, t) + side * offset, r)],
        color,
        depth: depthOf(mix(from, to, .5)) + (facing > -.25 ? .03 : -.03),
        shade: .8,
      );
    }

    for (final (i, arm) in body.arms.indexed) {
      final (root, elbow, hand) = (arm.root, arm.joint, arm.tip);
      toned([(root, .056), (elbow, .042)], Tone.skin);
      toned([
        (elbow, .042),
        (mix(elbow, hand, .35), .044),
        (hand, .03),
      ], Tone.skin);
      if (body.palms.isEmpty) {
        toned([(hand, .042)], Tone.skin);
      } else {
        toned([(hand, .034), (body.palms[i], .036)], Tone.skin);
      }
      bulge(BodyMuscle.triceps, root, elbow, arm.bend, .028, const [
        (.25, .044),
        (.55, .043),
        (.92, .03),
      ]);
      bulge(BodyMuscle.biceps, root, elbow, -arm.bend, .028, const [
        (.3, .036),
        (.6, .044),
        (.88, .03),
      ]);
      bulge(BodyMuscle.forearms, elbow, hand, -arm.bend, .004, const [
        (.08, .042),
        (.35, .047),
        (.8, .032),
      ]);
      final delt = [(root, .07), (mix(root, elbow, .35), .055)];
      balls(
        delt,
        muscle(BodyMuscle.shoulders, Tone.skin),
        depth: depthOf(mix(root, elbow, .3)) + .04,
      );
    }
    for (final (i, leg) in body.legs.indexed) {
      final toes = body.feet[i];
      final (root, knee, ankle) = (leg.root, leg.joint, leg.tip);
      final middle = depthOf(mix(root, knee, .5));
      toned(
        [(mix(root, knee, .5), .072), (knee, .058)],
        Tone.skin,
        depth: middle,
      );
      toned(
        [(root, .088), (mix(root, knee, .55), .072)],
        Tone.shorts,
        depth: middle + .001,
      );
      toned([
        (knee, .057),
        (mix(knee, ankle, .3), .054),
        (ankle, .036),
      ], Tone.skin);
      bulge(BodyMuscle.quads, root, knee, leg.bend, .026, const [
        (.18, .064),
        (.5, .066),
        (.88, .046),
      ]);
      bulge(BodyMuscle.hamstrings, root, knee, -leg.bend, .026, const [
        (.2, .058),
        (.5, .056),
        (.9, .036),
      ]);
      bulge(BodyMuscle.calves, knee, ankle, -leg.bend, .018, const [
        (.12, .04),
        (.35, .05),
        (.7, .03),
      ]);
      final sole = body.soles[i];
      toned([
        (ankle + sole * .045, .042),
        (ankle + sole * .055 + toes * .14, .032),
      ], Tone.shoes);
    }
  }

  /// The edges of everything so far, before scaling.
  Rect get bounds {
    var box = Rect.fromPoints(
      _parts.first.faces.first.$1.first,
      _parts.first.faces.first.$1.first,
    );
    for (final part in _parts) {
      for (final p in part.faces.first.$1) {
        box = box.expandToInclude(Rect.fromPoints(p, p));
      }
    }
    return box;
  }

  void paint(Canvas canvas) {
    // List.sort may swap parts at the same depth, so the order breaks ties.
    final order = [for (var i = 0; i < _parts.length; i++) i]
      ..sort((a, b) {
        final byDepth = _parts[a].depth.compareTo(_parts[b].depth);
        return byDepth == 0 ? a - b : byDepth;
      });
    for (final i in order) {
      for (final (points, color) in _parts[i].faces) {
        canvas.drawPath(
          Path()..addPolygon(points, true),
          Paint()..color = color,
        );
      }
    }
  }

  static List<Offset> _hull(List<Offset> points) {
    points.sort((a, b) {
      final byX = a.dx.compareTo(b.dx);
      return byX == 0 ? a.dy.compareTo(b.dy) : byX;
    });
    List<Offset> half(Iterable<Offset> points) {
      final out = <Offset>[];
      for (final p in points) {
        while (out.length > 1) {
          final a = out[out.length - 2];
          final (u, v) = (out.last - a, p - a);
          if (u.dx * v.dy - u.dy * v.dx > 0) break;
          out.removeLast();
        }
        out.add(p);
      }
      return out..removeLast();
    }

    return [...half(points), ...half(points.reversed)];
  }
}
