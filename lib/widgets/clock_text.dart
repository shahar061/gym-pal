import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'counts.dart';

/// A countdown whose digits all take the same width, so it doesn't jitter.
class ClockText extends StatelessWidget {
  const ClockText(this.time, {super.key, required this.style});

  final Duration time;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final digit = [for (var i = 0; i < 10; i++) _width('$i')].reduce(math.max);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final c in clockTime(time).characters)
          SizedBox(
            width: c == ':' ? null : digit,
            child: Text(
              c,
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: style,
            ),
          ),
      ],
    );
  }

  double _width(String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
