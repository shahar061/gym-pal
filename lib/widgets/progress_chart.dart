import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../theme/gym_theme.dart';
import 'counts.dart';
import 'dates.dart';
import 'plate.dart';

/// An exercise over time. Each workout is a plate as high as its heaviest set,
/// with that set's reps in the middle, so both kinds of progress show. Without
/// weight, the height is the reps.
class ProgressChart extends StatelessWidget {
  const ProgressChart({super.key, required this.history, required this.onOpen});

  final ExerciseHistory history;
  final ValueChanged<ExerciseLog> onOpen;

  static const _columnWidth = 52.0;
  static const _plotHeight = 190.0;
  static const _plateSize = 36.0;

  /// A smaller difference than this doesn't fill the whole height, or one small
  /// step would look like a leap.
  double get _leastRange => history.bodyweight ? 6 : 10;

  double _value(ExerciseLog log) =>
      history.bodyweight ? log.best.reps.toDouble() : log.best.kg;

  @override
  Widget build(BuildContext context) {
    final logs = history.logs;
    final values = [for (final log in logs) _value(log)];
    final low = values.reduce(math.min);
    final range = math.max(values.reduce(math.max) - low, _leastRange);
    // Room above for the weight.
    const top = _plateSize / 2 + 24;
    const bottom = _plotHeight - _plateSize / 2;
    final ys = [
      for (final v in values) bottom - (v - low) / range * (bottom - top),
    ];
    return SizedBox(
      height: _plotHeight + 48,
      child: Align(
        alignment: Alignment.centerLeft,
        // The newest is on the right, where the list starts.
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          reverse: true,
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          itemExtent: _columnWidth,
          itemCount: logs.length,
          itemBuilder: (context, i) => _column(
            log: logs[i],
            older: i + 1 < logs.length ? logs[i + 1] : null,
            y: ys[i],
            olderY: i + 1 < logs.length ? ys[i + 1] : null,
            newerY: i > 0 ? ys[i - 1] : null,
          ),
        ),
      ),
    );
  }

  Widget _column({
    required ExerciseLog log,
    required ExerciseLog? older,
    required double y,
    required double? olderY,
    required double? newerY,
  }) {
    final best = log.best;
    final newWeight = best.kg != 0 && best.kg != older?.best.kg;
    final newMonth =
        older == null ||
        older.start.month != log.start.month ||
        older.start.year != log.start.year;
    return Semantics(
      button: true,
      label: '${dateText(log.start)}, ${setText(best.kg, best.reps)}',
      excludeSemantics: true,
      onTap: () => onOpen(log),
      child: InkWell(
        onTap: () => onOpen(log),
        borderRadius: BorderRadius.circular(16),
        child: CustomPaint(
          painter: _LinePainter(y: y, olderY: olderY, newerY: newerY),
          child: Stack(
            children: [
              if (newWeight)
                Positioned(
                  left: 0,
                  right: 0,
                  top: y - _plateSize / 2 - 22,
                  child: _label(
                    kgText(best.kg),
                    color: GymColors.ink,
                    weight: FontWeight.w700,
                  ),
                ),
              Positioned(
                left: (_columnWidth - _plateSize) / 2,
                top: y - _plateSize / 2,
                child: Plate(
                  color: log.color,
                  size: _plateSize,
                  hubColor: Colors.transparent,
                  child: _label(
                    '${best.reps}',
                    color: log.color.onFill,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: _plotHeight + 6,
                child: _label('${log.start.day}'),
              ),
              if (newMonth)
                Positioned(
                  left: 0,
                  right: 0,
                  top: _plotHeight + 24,
                  child: _label(
                    monthNames[log.start.month - 1].substring(0, 3),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Not scaled with the text size, like the days of the calendar. The list of
  // workouts below the chart has the same numbers.
  static Widget _label(
    String text, {
    Color color = GymColors.muted,
    FontWeight weight = FontWeight.w500,
  }) => Text(
    text,
    maxLines: 1,
    softWrap: false,
    textAlign: TextAlign.center,
    textScaler: TextScaler.noScaling,
    style: TextStyle(
      fontSize: 14,
      height: 1.3,
      fontWeight: weight,
      color: color,
    ),
  );
}

/// One column's part of the line, up to halfway to each neighbor.
class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.y,
    required this.olderY,
    required this.newerY,
  });

  final double y;
  final double? olderY;
  final double? newerY;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = GymColors.steel
      ..strokeWidth = 3;
    final middle = Offset(size.width / 2, y);
    if (olderY case final older?) {
      canvas.drawLine(Offset(0, (y + older) / 2), middle, paint);
    }
    if (newerY case final newer?) {
      canvas.drawLine(middle, Offset(size.width, (y + newer) / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.y != y || old.olderY != olderY || old.newerY != newerY;
}
