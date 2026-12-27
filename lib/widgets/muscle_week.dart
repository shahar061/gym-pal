import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/session.dart';
import '../models/training.dart';
import '../pro_scope.dart';
import '../program_scope.dart';
import '../screens/limit_sheet.dart';
import '../theme/gym_theme.dart';
import 'body_figure.dart';
import 'counts.dart';
import 'dates.dart';
import 'history_loader.dart';
import 'plate.dart';

/// Arrows to the month or week before and after. Null turns one off.
class PeriodArrows extends StatelessWidget {
  const PeriodArrows({
    super.key,
    required this.period,
    required this.onBefore,
    required this.onAfter,
  });

  /// "Month" or "Week".
  final String period;
  final VoidCallback? onBefore;
  final VoidCallback? onAfter;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: '$period before',
        onPressed: onBefore,
        icon: const Icon(Icons.chevron_left_rounded, size: 32),
      ),
      IconButton(
        tooltip: '$period after',
        onPressed: onAfter,
        icon: const Icon(Icons.chevron_right_rounded, size: 32),
      ),
    ],
  );
}

/// One week on the body figure: each muscle wears the color of the workout that
/// trained it, and the ones still waiting are named.
class MuscleWeek extends StatefulWidget {
  const MuscleWeek({super.key, required this.today, required this.sessions});

  final DateTime today;

  /// Newest first.
  final List<SessionSummary> sessions;

  @override
  State<MuscleWeek> createState() => _MuscleWeekState();
}

class _MuscleWeekState extends State<MuscleWeek> {
  /// Null for the current week, also after a new one starts.
  DateTime? _chosen;

  /// The first day of the week that [day] is in.
  DateTime _weekOf(DateTime day) {
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return _plusDays(day, -((day.weekday - firstDay + 7) % 7));
  }

  /// Counts days, not hours, because some days have 23 or 25 of them.
  static DateTime _plusDays(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  @override
  Widget build(BuildContext context) {
    final thisWeek = _weekOf(widget.today);
    final week = _chosen ?? thisWeek;
    final current = week == thisWeek;
    final end = _plusDays(week, 7);
    bool inWeek(DateTime t) => !t.isBefore(week) && t.isBefore(end);

    // Oldest first, the order they were done in.
    final sessions = [
      for (final s in widget.sessions.reversed)
        if (inWeek(s.start)) s,
    ];
    final first = widget.sessions.lastOrNull?.start;
    final hasOlder = first != null && first.isBefore(week);
    void move(int days) => setState(() {
      final to = _plusDays(week, days);
      _chosen = to == thisWeek ? null : to;
    });

    Future<void> moveBack() async {
      final from = ProScope.of(context).chartsFrom;
      if (from != null && !week.isAfter(from)) {
        if (!await showLimit(context, ProLimit.charts) || !mounted) return;
      }
      move(-7);
    }

    final done = count(sessions.length, 'workout');
    return HistoryLoader(
      load: (sessions) => sessions.exercises(),
      builder: (context, history) {
        final program = ProgramScope.of(context);
        final work = musclesTrained([
          for (final e in history)
            if (program.exercise(e.exerciseId) case final exercise?)
              for (final log in e.logs)
                if (inWeek(log.start))
                  (exercise: exercise, sets: log.sets.length, color: log.color),
        ]);
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(switch (week) {
                        _ when current => 'This week',
                        _ when week == _plusDays(thisWeek, -7) => 'Last week',
                        _ => dateText(week),
                      }, style: displayStyle(38)),
                    ),
                  ),
                ),
                if (hasOlder || !current)
                  PeriodArrows(
                    period: 'Week',
                    onBefore: hasOlder ? moveBack : null,
                    onAfter: current ? null : () => move(7),
                  ),
              ],
            ),
            Text(
              '${_days(week, _plusDays(week, 6))}, '
              '$done${current ? ' so far' : ''}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            BodyFigure.workouts(work, height: 300),
            const SizedBox(height: 14),
            if (work.isEmpty)
              Text(
                current
                    ? 'Finish a workout and its muscles light up here.'
                    : 'No muscles trained this week.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              )
            else ...[
              _workouts(sessions),
              const SizedBox(height: 16),
              _Missed(musclesMissed(work), current: current),
              const SizedBox(height: 10),
              for (final MapEntry(key: m, value: w) in work.entries)
                if (!w.helpedOnly) _muscle(m, w),
            ],
          ],
        );
      },
    );
  }

  /// "13 to 19 December", or "29 November to 5 December".
  static String _days(DateTime from, DateTime to) =>
      '${from.month == to.month ? '${from.day}' : dateText(from)} '
      'to ${dateText(to)}';

  /// Which color is which workout.
  Widget _workouts(List<SessionSummary> sessions) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 22,
    runSpacing: 8,
    children: [
      for (final (name, color) in {
        for (final s in sessions) (s.workoutName, s.color),
      })
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Plate(color: color, size: 24),
            Flexible(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
    ],
  );

  Widget _muscle(BodyMuscle muscle, MuscleWork work) {
    const style = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          spacing: 14,
          children: [
            Plate(color: work.color, size: 28),
            Expanded(child: Text(muscle.label, style: style)),
            Text(count(work.sets, 'set'), style: style),
          ],
        ),
      ),
    );
  }
}

/// The muscles that got no work this week.
class _Missed extends StatelessWidget {
  const _Missed(this.muscles, {required this.current});

  final List<BodyMuscle> muscles;

  /// The week is still going on.
  final bool current;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 13, 20, 14),
    decoration: BoxDecoration(
      color: GymColors.white,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          current ? 'Still to train' : 'Not trained',
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: GymColors.muted),
        ),
        Text(
          muscles.isEmpty
              ? 'Nothing, you got them all'
              : muscleList(muscles, sentence: true),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
