import 'package:vector_math/vector_math_64.dart';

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

  void kettlebell(Vector3 top) {
    toned([(top + Vector3(0, -.13, 0), .085)], Tone.plate);
    for (final side in [1.0, -1.0]) {
      rod(
        top + Vector3(0, .01, .05 * side),
        top + Vector3(0, -.09, .06 * side),
        radius: .014,
        tone: Tone.plate,
      );
    }
    rod(
      top + Vector3(0, .01, -.05),
      top + Vector3(0, .01, .05),
      radius: .014,
      tone: Tone.plate,
    );
  }
}
