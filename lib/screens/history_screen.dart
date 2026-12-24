import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/plate.dart';

/// One month: each trained day wears the plate of its workout.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.month, required this.sessions});

  final DateTime month;
  final List<SessionSummary> sessions;

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];
  static const _weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final inMonth =
        sessions
            .where(
              (s) => s.start.year == month.year && s.start.month == month.month,
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(_months[month.month - 1], style: displayStyle(44)),
          ),
          const SizedBox(height: 8),
          Text(
            inMonth.isEmpty
                ? 'Finish a workout and its plate lands on that day.'
                : '${count(inMonth.length, 'workout')} so far',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 22),
          _calendar(context, inMonth),
          const SizedBox(height: 22),
          for (final s in inMonth.take(3))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                spacing: 14,
                children: [
                  Plate(color: s.color, size: 44),
                  Expanded(child: Text(s.workoutName, style: displayStyle(20))),
                  Text(
                    '${_weekdays[s.start.weekday % 7]} ${s.start.day}, '
                    '${math.max(1, s.length.inMinutes)} min',
                    style: text.bodyMedium!.copyWith(color: GymColors.muted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _calendar(BuildContext context, List<SessionSummary> inMonth) {
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final leading =
        (DateTime(month.year, month.month).weekday - firstDay + 7) % 7;
    final days = DateTime(month.year, month.month + 1, 0).day;
    // Newest first, so the first match is the day's latest workout.
    final byDay = <int, SessionSummary>{};
    for (final s in inMonth) {
      byDay.putIfAbsent(s.start.day, () => s);
    }
    final cells = [
      for (var i = 0; i < leading; i++) const SizedBox(),
      for (var day = 1; day <= days; day++) _day(day, byDay[day]),
    ];
    return Column(
      spacing: 6,
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    _weekdays[(firstDay + i) % 7],
                    textScaler: TextScaler.noScaling,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
          ],
        ),
        for (var row = 0; row < cells.length; row += 7)
          Row(
            children: [
              for (var i = row; i < row + 7; i++)
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: i < cells.length ? cells[i] : null,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _day(int day, SessionSummary? session) {
    final label = Text(
      '$day',
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: 16,
        fontWeight: session == null ? FontWeight.w400 : FontWeight.w700,
        color: session?.color.onFill ?? GymColors.muted,
      ),
    );
    if (session == null) return Center(child: label);
    return Semantics(
      label: '$day, ${session.workoutName}',
      excludeSemantics: true,
      child: Center(
        child: Plate(
          color: session.color,
          size: 44,
          hubColor: Colors.transparent,
          child: label,
        ),
      ),
    );
  }
}
