import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/training.dart';
import '../theme/gym_theme.dart';
import 'body_shapes.dart';
import 'counts.dart';

/// The color of a muscle that helps, next to [main] on a chalk background.
Color helpingColor(Color main) =>
    Color.lerp(main, GymColors.white, main == GymColors.ink ? 0.47 : 0.55)!;

/// The body from the front and from the back, with a weight plate for a head.
class BodyFigure extends StatelessWidget {
  const BodyFigure._({
    super.key,
    required this.label,
    required this.height,
    required this.colors,
    required this._body,
    required this._rest,
    required this._hub,
  });

  /// One exercise, in the color of the workout it was done in.
  factory BodyFigure.exercise(
    Exercise exercise, {
    Key? key,
    required Color color,
    required double height,
  }) => BodyFigure._onChalk(
    key: key,
    label: [
      'Trains ${muscleList(exercise.main)}',
      if (exercise.helping.isNotEmpty)
        'helped by ${muscleList(exercise.helping)}',
    ].join(', '),
    height: height,
    colors: {
      for (final m in exercise.helping) m: helpingColor(color),
      for (final m in exercise.main) m: color,
    },
  );

  /// Several workouts, each muscle in the color that trained it most.
  factory BodyFigure.workouts(
    Map<BodyMuscle, MuscleWork> work, {
    Key? key,
    required double height,
  }) => BodyFigure._onChalk(
    key: key,
    label: _workLabel(work),
    height: height,
    colors: {
      for (final MapEntry(key: m, value: w) in work.entries)
        m: w.helpedOnly ? helpingColor(w.color.fill) : w.color.fill,
    },
  );

  /// One workout, drawn on a background of its [color].
  factory BodyFigure.onColor(
    Map<BodyMuscle, MuscleWork> work, {
    Key? key,
    required PlateColor color,
    required double height,
  }) {
    Color shade(double by) => Color.lerp(color.fill, Colors.black, by)!;
    return BodyFigure._(
      key: key,
      label: _workLabel(work),
      height: height,
      body: shade(0.12),
      rest: shade(0.25),
      hub: color.fill,
      colors: {
        for (final MapEntry(key: m, value: w) in work.entries)
          m: w.helpedOnly
              ? Color.lerp(color.fill, color.onFill, 0.55)!
              : color.onFill,
      },
    );
  }

  const BodyFigure._onChalk({
    Key? key,
    required String label,
    required double height,
    required Map<BodyMuscle, Color> colors,
  }) : this._(
         key: key,
         label: label,
         height: height,
         colors: colors,
         body: const Color(0xFFD5DBE1),
         rest: const Color(0xFFBDC4CD),
         hub: GymColors.chalk,
       );

  static String _workLabel(Map<BodyMuscle, MuscleWork> work) =>
      work.isEmpty ? 'No muscles trained' : 'Trained ${muscleList(work.keys)}';

  /// What a screen reader says.
  final String label;

  /// The most it takes. It gets smaller to fit both sides next to each other.
  final double height;

  /// Muscles left out are drawn as not trained.
  final Map<BodyMuscle, Color> colors;
  final Color _body;
  final Color _rest;
  final Color _hub;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    container: true,
    image: true,
    child: LayoutBuilder(
      builder: (context, constraints) {
        const shape = BodyPainter.size;
        final scale = math.min(
          height / shape.height,
          constraints.maxWidth / 2 / shape.width,
        );
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final front in [true, false])
              CustomPaint(
                size: shape * scale,
                painter: BodyPainter(
                  front: front,
                  colors: colors,
                  body: _body,
                  rest: _rest,
                  hub: _hub,
                ),
              ),
          ],
        );
      },
    ),
  );
}

class BodyPainter extends CustomPainter {
  const BodyPainter({
    required this.front,
    required this.colors,
    required this.body,
    required this.rest,
    required this.hub,
  });

  /// The size of the drawing in its own units.
  static const size = Size(200, 432);
  static const _top = 7.0;

  final bool front;
  final Map<BodyMuscle, Color> colors;
  final Color body;
  final Color rest;
  final Color hub;

  static final _outline = _bodyPath();
  static final _front = _musclePaths(frontMuscles);
  static final _back = _musclePaths(backMuscles);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / BodyPainter.size.width)
      ..translate(BodyPainter.size.width / 2, -_top);
    const head = Offset(0, 30);
    canvas
      ..drawCircle(head, 22, Paint()..color = rest)
      ..drawCircle(
        head,
        12.5,
        Paint()..color = Color.lerp(rest, Colors.black, 0.1)!,
      )
      ..drawCircle(head, 4.6, Paint()..color = hub)
      ..drawPath(_outline, Paint()..color = body);
    for (final (muscle, path) in front ? _front : _back) {
      canvas.drawPath(path, Paint()..color = colors[muscle] ?? rest);
    }
  }

  @override
  bool shouldRepaint(BodyPainter old) =>
      old.front != front ||
      old.body != body ||
      old.rest != rest ||
      old.hub != hub ||
      !mapEquals(old.colors, colors);

  static List<Offset> _points(String text) => [
    for (final point in text.split(' '))
      if (point.split(',') case [final x, final y])
        Offset(double.parse(x), double.parse(y)),
  ];

  static List<Offset> _mirror(List<Offset> points) => [
    for (final p in points) Offset(-p.dx, p.dy),
  ];

  static Path _bodyPath() {
    final right = _points(bodyOutline);
    final left = _mirror(right).reversed.toList();
    final path = Path()..moveTo(right.first.dx, right.first.dy);
    _curve(path, right, (i) => right[i.clamp(0, right.length - 1)]);
    path.lineTo(left.first.dx, left.first.dy);
    _curve(path, left, (i) => left[i.clamp(0, left.length - 1)]);
    return path..close();
  }

  static List<(BodyMuscle, Path)> _musclePaths(
    List<(BodyMuscle, String)> shapes,
  ) => [
    for (final (muscle, text) in shapes)
      for (final points in [_points(text), _mirror(_points(text))])
        (muscle, _closed(points)),
  ];

  static Path _closed(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    _curve(path, [...points, points.first], (i) => points[i % points.length]);
    return path..close();
  }

  /// Runs smoothly through [points] (a Catmull-Rom spline). [at] also answers
  /// for the points just before the first and after the last.
  static void _curve(Path path, List<Offset> points, Offset Function(int) at) {
    for (var i = 0; i < points.length - 1; i++) {
      final a = at(i) + (at(i + 1) - at(i - 1)) / 6;
      final b = at(i + 1) - (at(i + 2) - at(i)) / 6;
      final to = at(i + 1);
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, to.dx, to.dy);
    }
  }
}
