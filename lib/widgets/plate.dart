import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/gym_theme.dart';

/// A weight plate seen from the front.
class Plate extends StatelessWidget {
  const Plate({
    super.key,
    required this.color,
    required this.size,
    this.hubColor = GymColors.chalk,
    this.hubFraction = 0.2,
    this.rimLabels = const [],
    this.child,
  });

  final PlateColor color;
  final double size;
  final Color hubColor;

  /// Width of the center hole as a share of [size].
  final double hubFraction;

  /// Lettering cast around the rim, clockwise from the top.
  final List<String> rimLabels;

  /// Drawn in the middle, on the hub.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: PlatePainter(
        color: color,
        hubColor: hubColor,
        hubFraction: hubFraction,
        rimLabels: rimLabels,
      ),
      child: SizedBox.square(
        dimension: size,
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}

class PlatePainter extends CustomPainter {
  const PlatePainter({
    required this.color,
    required this.hubColor,
    required this.hubFraction,
    required this.rimLabels,
  });

  final PlateColor color;
  final Color hubColor;
  final double hubFraction;
  final List<String> rimLabels;

  static const _shade = Color(0x29000000);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(center, radius, Paint()..color = color.fill);
    canvas.drawCircle(
      center,
      radius * 0.93,
      Paint()
        ..color = _shade
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.025,
    );
    canvas.drawCircle(center, radius * 0.59, Paint()..color = _shade);
    canvas.drawCircle(center, radius * hubFraction, Paint()..color = hubColor);
    if (rimLabels.isNotEmpty) _paintRim(canvas, center, radius);
  }

  void _paintRim(Canvas canvas, Offset center, double radius) {
    final baseline = radius * 0.76;
    final circumference = 2 * math.pi * baseline;
    final baseSize = radius * 0.105;
    var labels = [...rimLabels];
    var painters = _layOut(labels, baseSize);
    // Leave out the last labels rather than shrink the lettering too far.
    while (labels.length > 1 && _width(painters) * 0.7 > circumference) {
      labels.removeLast();
      _dispose(painters);
      painters = _layOut(labels, baseSize);
    }
    // Go round again when there is too little lettering to fill the rim.
    final repeats = circumference ~/ (_width(painters) * 1.15);
    if (repeats > 1) {
      labels = [for (var i = 0; i < repeats; i++) ...labels];
      _dispose(painters);
      painters = _layOut(labels, baseSize);
    }
    if (_width(painters) > circumference) {
      final size = baseSize * circumference / _width(painters) * 0.98;
      _dispose(painters);
      painters = _layOut(labels, size);
    }
    final gap = (circumference - _width(painters)) / painters.length;

    var angle = 0.0;
    for (final p in painters) {
      final advance = (p.width + gap) / baseline;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle + advance / 2);
      p.paint(canvas, Offset(-p.width / 2, -baseline - p.height * 0.7));
      canvas.restore();
      angle += advance;
      p.dispose();
    }
  }

  /// One painter per letter, with a dot after each label.
  List<TextPainter> _layOut(List<String> labels, double fontSize) => [
    for (final label in labels)
      for (final glyph in [...label.characters, ' ', '•', ' '])
        TextPainter(
          text: TextSpan(
            text: glyph,
            style: TextStyle(
              fontFamily: 'Onest',
              fontWeight: FontWeight.w600,
              fontSize: fontSize,
              color: color.onFill,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
  ];

  static double _width(List<TextPainter> painters) =>
      painters.fold(0, (sum, p) => sum + p.width);

  static void _dispose(List<TextPainter> painters) {
    for (final p in painters) {
      p.dispose();
    }
  }

  @override
  bool shouldRepaint(PlatePainter old) =>
      old.color != color ||
      old.hubColor != hubColor ||
      old.hubFraction != hubFraction ||
      !listEquals(old.rimLabels, rimLabels);
}
