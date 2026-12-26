import 'package:vector_math/vector_math_64.dart';

import '../lifter_body.dart';
import '../lifter_stage.dart';

/// Gear that several exercises share.
extension Gear on Stage {
  void flatBench() {
    box(Vector3(-.16, .19, 0), Vector3(.08, .38, .26), Tone.frame);
    box(Vector3(.46, .19, 0), Vector3(.08, .38, .26), Tone.frame);
    box(Vector3(.1, .415, 0), Vector3(.96, .07, .28), Tone.pad);
  }

  void seat({double x = 0}) {
    box(Vector3(x - .05, .17, 0), Vector3(.1, .34, .2), Tone.frame);
    box(Vector3(x + .05, .38, 0), Vector3(.34, .07, .28), Tone.pad);
  }

  /// The weight stack of a machine.
  void tower(double x, double height) => box(
    Vector3(x, height / 2, 0),
    Vector3(.12, height, .3),
    Tone.frame,
    behind: depthOf(Vector3(x, 0, 0)) < 0,
  );

  void pullUpBar() {
    rod(Vector3(0, 2.15, -.62), Vector3(0, 2.15, .62), radius: .018);
    for (final side in [1.0, -1.0]) {
      box(
        Vector3(0, 1.08, .64 * side),
        Vector3(.07, 2.16, .06),
        Tone.frame,
        behind: false,
      );
      box(Vector3(0, .03, .64 * side), Vector3(.7, .06, .08), Tone.frame);
    }
  }

  void dipBars() {
    for (final side in [1.0, -1.0]) {
      rod(
        Vector3(-.4, 1.04, .3 * side),
        Vector3(.4, 1.04, .3 * side),
        radius: .02,
        tone: Tone.frame,
      );
      for (final x in [-.38, .38]) {
        box(
          Vector3(x, .52, .3 * side),
          Vector3(.05, 1.04, .05),
          Tone.frame,
          behind: false,
        );
      }
    }
  }

  /// Held at [top], hanging [down].
  void kettlebell(Vector3 top, [Vector3? down]) {
    final way = down ?? Vector3(0, -1, 0);
    toned([(top + way * .13, .085)], Tone.plate);
    for (final side in [1.0, -1.0]) {
      rod(
        top - way * .01 + Vector3(0, 0, .05 * side),
        top + way * .09 + Vector3(0, 0, .06 * side),
        radius: .014,
        tone: Tone.plate,
      );
    }
    rod(
      top - way * .01 - Vector3(0, 0, .05),
      top - way * .01 + Vector3(0, 0, .05),
      radius: .014,
      tone: Tone.plate,
    );
  }

  /// A bench across the way the lifter faces.
  void crossBench(double x, double height) {
    box(
      Vector3(x, height / 2 - .04, 0),
      Vector3(.2, height - .07, .8),
      Tone.frame,
    );
    box(Vector3(x, height - .035, 0), Vector3(.3, .07, 1), Tone.pad);
  }

  void declineBench(Body body) {
    box(Vector3(-.1, .15, 0), Vector3(.08, .3, .26), Tone.frame);
    box(Vector3(.55, .24, 0), Vector3(.08, .48, .2), Tone.frame);
    box(Vector3(.62, .53, 0), Vector3(.36, .07, .26), Tone.pad, angle: 15);
    backrest(body, .84);
    rod(
      Vector3(.86, .5, -.24),
      Vector3(.86, .5, .24),
      radius: .05,
      tone: Tone.pad,
    );
  }

  /// An incline bench with the lifter's chest on it.
  void chestPad(Body body) {
    final back = depthOf(body.front) < 0;
    box(
      body.at(.23, .15, 0),
      Vector3(.62, .06, .28),
      Tone.pad,
      angle: 90 - body.leanDegrees,
      // Hides the lifter when seen from the front.
      depth: back ? null : depthOf(body.at(.2, 0, 0)) + .12,
      behind: back,
    );
    final foot = body.at(.3, .18, 0);
    box(
      Vector3(foot.x, foot.y / 2, 0),
      Vector3(.08, foot.y, .1),
      Tone.frame,
      behind: false,
    );
  }

  /// The rails of a Smith machine, for a bar at [x].
  void smithRails(double x) {
    for (final side in [1.0, -1.0]) {
      final z = .54 * side;
      rod(Vector3(x, 0, z), Vector3(x, 2.1, z), radius: .02, tone: Tone.frame);
      box(Vector3(x, .03, z), Vector3(.7, .06, .08), Tone.frame);
    }
    rod(
      Vector3(x, 2.1, -.54),
      Vector3(x, 2.1, .54),
      radius: .02,
      tone: Tone.frame,
    );
  }

  /// A cable tower on each side, with pulleys at [height]. With [crossed]
  /// each hand holds the cable from the other side.
  void towers(Body body, double height, {double x = 0, bool crossed = false}) {
    for (final arm in body.arms) {
      final side = arm.root.z.sign * (crossed ? -1 : 1);
      box(
        Vector3(x, 1.05, 1.05 * side),
        Vector3(.14, 2.1, .1),
        Tone.frame,
        behind: depthOf(Vector3(0, 0, side)) < 0,
      );
      final pulley = Vector3(x, height, .98 * side);
      rod(pulley, arm.tip, radius: .006);
      disc(pulley, .045, .03, axis: Vector3(1, 0, 0));
    }
  }

  /// A straight handle in both hands, reaching [half] to each side.
  void handle(Vector3 center, double half) => rod(
    center - Vector3(0, 0, half),
    center + Vector3(0, 0, half),
    radius: .014,
  );

  /// A rope from [knot] to both hands.
  void rope(Body body, Vector3 knot) {
    for (final arm in body.arms) {
      rod(knot, arm.tip, tone: Tone.pad);
    }
  }

  void legPress(Body body) {
    final foot = body.legs.first.tip;
    final plate = Vector3(foot.x + .02, foot.y + .13, 0);
    this
      ..box(Vector3(-.12, .13, 0), Vector3(.5, .26, .3), Tone.frame)
      ..box(Vector3(.02, .28, 0), Vector3(.34, .07, .34), Tone.pad)
      ..backrest(body, .76)
      ..box(plate, Vector3(.05, .42, .5), Tone.steel, angle: 45, behind: false);
    for (final side in [1.0, -1.0]) {
      this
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
  }

  void ball(Vector3 center, double radius, [Tone tone = Tone.pad]) =>
      toned([(center, radius)], tone);

  void band(Vector3 from, Vector3 to) =>
      rod(from, to, radius: .01, tone: Tone.pad);

  /// Bands or chains from both ends of a bar at [center] to the floor, or to
  /// the rack above.
  void ties(Vector3 center, {bool up = false, bool chains = false}) {
    for (final side in [1.0, -1.0]) {
      final end = Vector3(center.x, center.y, .52 * side);
      rod(
        end,
        Vector3(center.x, up ? 2.2 : 0, .52 * side),
        radius: chains ? .022 : .01,
        tone: chains ? Tone.steel : Tone.pad,
      );
    }
    if (up) {
      rod(
        Vector3(center.x, 2.2, -.7),
        Vector3(center.x, 2.2, .7),
        radius: .025,
        tone: Tone.frame,
      );
    }
  }

  /// A box to stand on or jump to.
  void block(double x, double height, {double deep = .42, double width = .7}) =>
      box(Vector3(x, height / 2, 0), Vector3(deep, height, width), Tone.frame);

  /// A bar with one end on the floor at [foot] and a plate past [hand].
  void landmine(Vector3 hand, {double foot = -1, double past = .24}) {
    final base = Vector3(foot, .05, 0);
    final along = (hand - base).normalized();
    rod(base, hand + along * (past + .1), radius: .016);
    disc(hand + along * past, .18, .05, axis: along);
  }

  /// Straps from a point high up to both hands.
  void straps(Body body, Vector3 top) {
    for (final arm in body.arms) {
      rod(top, arm.tip, radius: .009, tone: Tone.pad);
    }
  }

  /// A kettlebell in each hand, or in the right hand only.
  void kettlebells(Body body, {bool left = true, Vector3? way}) {
    for (final arm in left ? body.arms : body.arms.take(1)) {
      final side = arm.root.z.sign;
      kettlebell(
        arm.tip,
        way == null ? null : Vector3(way.x, way.y, way.z * side),
      );
    }
  }

  /// A loaded sled on the floor.
  void sled(double x) {
    box(Vector3(x, .05, 0), Vector3(.7, .06, .5), Tone.frame);
    rod(Vector3(x, .05, 0), Vector3(x, .5, 0), radius: .025, tone: Tone.frame);
    for (final y in [.12, .19]) {
      disc(Vector3(x, y, 0), .2, .06, axis: Vector3(0, 1, 0));
    }
  }

  /// Pads on the shoulders, on a machine in front of the lifter.
  void shoulderPads(Body body) {
    final shoulder = body.at(0, 0, 0);
    box(
      Vector3(.62, .95, 0),
      Vector3(.1, 1.9, .16),
      Tone.frame,
      behind: depthOf(Vector3(1, 0, 0)) < 0,
    );
    final lift = body.arms.first.root.y - shoulder.y;
    box(
      Vector3(.4, shoulder.y + lift + .13, 0),
      Vector3(.4, .06, .1),
      Tone.frame,
      behind: false,
    );
    for (final side in [1.0, -1.0]) {
      box(
        Vector3(shoulder.x + .06, shoulder.y + lift + .115, .16 * side),
        Vector3(.32, .07, .13),
        Tone.pad,
        behind: false,
      );
    }
  }
}
