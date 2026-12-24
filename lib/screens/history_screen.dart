import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../program_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/dates.dart';
import '../widgets/form_sheet.dart';
import '../widgets/history_loader.dart';
import '../widgets/plate.dart';
import 'exercise_screen.dart';
import 'session_screen.dart';

/// Finished workouts by day, or by exercise.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.today, required this.sessions});

  final DateTime today;

  /// Newest first.
  final List<SessionSummary> sessions;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _byExercise = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Row(
          spacing: 8,
          children: [
            for (final (label, byExercise) in [
              ('Calendar', false),
              ('Exercises', true),
            ])
              ChoicePill(
                label: label,
                selected: byExercise == _byExercise,
                onTap: () => setState(() => _byExercise = byExercise),
              ),
          ],
        ),
      ),
      Expanded(
        child: _byExercise
            ? const _Exercises()
            : _Calendar(today: widget.today, sessions: widget.sessions),
      ),
    ],
  );
}

/// Every exercise done so far with its best set.
class _Exercises extends StatelessWidget {
  const _Exercises();

  @override
  Widget build(BuildContext context) => HistoryLoader(
    load: (sessions) => sessions.exercises(),
    builder: (context, all) => ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
      itemCount: all.length + 1,
      itemBuilder: (context, i) => i > 0
          ? _exercise(context, all[i - 1])
          : Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                all.isEmpty
                    ? 'Finish a workout and your best sets show up here.'
                    : 'Your best set of each',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
    ),
  );

  Widget _exercise(BuildContext context, ExerciseHistory e) {
    final times = e.logs.length;
    const strong = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
    return InkWell(
      onTap: () => ExerciseScreen.open(context, e.exerciseId),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          spacing: 14,
          children: [
            Plate(color: e.best.color, size: 44),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 2,
                children: [
                  // The set goes below the name when it doesn't fit beside it.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(
                        ProgramScope.of(context).nameOf(e.exerciseId) ?? e.name,
                        style: strong,
                      ),
                      Text(shortSetText(e.best.best), style: strong),
                    ],
                  ),
                  Text(
                    '${count(times, 'workout')}, last on '
                    '${dateText(e.logs.first.start)}',
                    style: Theme.of(context).textTheme.bodyMedium!
                        .copyWith(color: GymColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One month: each trained day wears the plate of its workout.
class _Calendar extends StatefulWidget {
  const _Calendar({required this.today, required this.sessions});

  final DateTime today;
  final List<SessionSummary> sessions;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  /// Null for the current month, also after a new one starts.
  DateTime? _chosen;

  DateTime get _current => DateTime(widget.today.year, widget.today.month);
  DateTime get _month => _chosen ?? _current;

  void _move(int months) => setState(() {
    final to = DateTime(_month.year, _month.month + months);
    _chosen = to == _current ? null : to;
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final inMonth = [
      for (final s in widget.sessions)
        if (s.start.year == _month.year && s.start.month == _month.month) s,
    ];
    final current = _month == _current;
    final first = widget.sessions.lastOrNull?.start;
    final hasOlder = first != null && first.isBefore(_month);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _month.year == widget.today.year
                          ? monthNames[_month.month - 1]
                          : '${monthNames[_month.month - 1]} ${_month.year}',
                      style: displayStyle(44),
                    ),
                  ),
                ),
              ),
              if (hasOlder || !current) ...[
                IconButton(
                  tooltip: 'Month before',
                  onPressed: hasOlder ? () => _move(-1) : null,
                  icon: const Icon(Icons.chevron_left_rounded, size: 32),
                ),
                IconButton(
                  tooltip: 'Month after',
                  onPressed: current ? null : () => _move(1),
                  icon: const Icon(Icons.chevron_right_rounded, size: 32),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(switch (inMonth.length) {
            0 when current =>
              'Finish a workout and its plate lands on that day.',
            0 => 'No workouts',
            final n when current => '${count(n, 'workout')} so far',
            final n => count(n, 'workout'),
          }, style: text.bodyLarge),
          const SizedBox(height: 22),
          _calendar(context, inMonth),
          const SizedBox(height: 16),
          for (final s in inMonth)
            InkWell(
              onTap: () => SessionScreen.open(context, s.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  spacing: 14,
                  children: [
                    Plate(color: s.color, size: 44),
                    Expanded(
                      // The date goes below a long name.
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          Text(s.workoutName, style: displayStyle(20)),
                          Text(
                            '${weekdayText(s.start)}, '
                            '${math.max(1, s.length.inMinutes)} min',
                            style: text.bodyMedium!.copyWith(
                              color: GymColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _calendar(BuildContext context, List<SessionSummary> inMonth) {
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final leading =
        (DateTime(_month.year, _month.month).weekday - firstDay + 7) % 7;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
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
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    weekdayNames[(firstDay + i) % 7],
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
                    height: 50,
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
      button: true,
      onTap: () => SessionScreen.open(context, session.id),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => SessionScreen.open(context, session.id),
        child: Center(
          child: Plate(
            color: session.color,
            size: 44,
            hubColor: Colors.transparent,
            child: label,
          ),
        ),
      ),
    );
  }
}
