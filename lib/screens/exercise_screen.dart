import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/session.dart';
import '../pro_scope.dart';
import '../program_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/body_figure.dart';
import '../widgets/counts.dart';
import '../widgets/dates.dart';
import '../widgets/history_loader.dart';
import '../widgets/lifter.dart';
import '../widgets/lifter_motions.dart';
import '../widgets/plate.dart';
import '../widgets/progress_chart.dart';
import 'limit_sheet.dart';
import 'session_screen.dart';

/// The muscles an exercise trains and how it has moved over time.
class ExerciseScreen extends StatelessWidget {
  const ExerciseScreen({super.key, required this.exerciseId});

  final String exerciseId;

  static void open(BuildContext context, String exerciseId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ExerciseScreen(exerciseId: exerciseId),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: HistoryLoader<ExerciseHistory?>(
        load: (sessions) async => (await sessions.exercises())
            .where((e) => e.exerciseId == exerciseId)
            .firstOrNull,
        builder: (context, history) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 8, 10, 0),
              child: BackButton(color: GymColors.ink),
            ),
            Expanded(
              child: history == null
                  ? _notDone(context)
                  : _history(context, history),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _notDone(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final exercise = ProgramScope.of(context).exercise(exerciseId);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (exercise != null) ...[
          _name(exercise.name),
          const SizedBox(height: 6),
          Text(exercise.equipment, style: text.bodyLarge),
          const SizedBox(height: 22),
          _Muscles(exercise: exercise, color: GymColors.ink, height: 366),
          const SizedBox(height: 26),
        ],
        Text(
          'Log a set and your progress shows up here.',
          style: text.bodyMedium!.copyWith(color: GymColors.muted),
        ),
      ],
    );
  }

  Widget _name(String name) =>
      Text(name, style: displayStyle(name.length > 14 ? 30 : 40));

  Widget _history(BuildContext context, ExerciseHistory history) {
    final text = Theme.of(context).textTheme;
    final exercise = ProgramScope.of(context).exercise(exerciseId);
    final logs = history.logs;
    final from = ProScope.of(context).chartsFrom;
    final chart = from == null ? history : history.since(from);
    return ListView.builder(
      padding: EdgeInsets.only(
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: logs.length + 1,
      itemBuilder: (context, i) => i > 0
          ? _LogRow(log: logs[i - 1])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _name(exercise?.name ?? history.name),
                      const SizedBox(height: 16),
                      if (exercise != null) ...[
                        _Muscles(
                          exercise: exercise,
                          color: history.best.color.fill,
                          height: 300,
                        ),
                        const SizedBox(height: 18),
                      ],
                      _BestSet(log: history.best),
                      const SizedBox(height: 26),
                      Text(
                        chart.bodyweight
                            ? 'Most reps, workout by workout'
                            : 'Heaviest set in kg, with its reps on the plate',
                        style: text.titleSmall,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                ProgressChart(
                  history: chart,
                  onOpen: (log) => SessionScreen.open(context, log.sessionId),
                ),
                if (chart.logs.length < logs.length)
                  TextButton(
                    onPressed: () => showLimit(context, ProLimit.charts),
                    child: Text('See all ${logs.length} workouts on the chart'),
                  ),
                const SizedBox(height: 14),
              ],
            ),
    );
  }
}

/// How to do the exercise, if there is an animation, and the muscles it trains.
class _Muscles extends StatelessWidget {
  const _Muscles({
    required this.exercise,
    required this.color,
    required this.height,
  });

  final Exercise exercise;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final motion = motions[exercise.id];
    if (motion == null) return _figure(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        LifterCard(motion: motion, exercise: exercise, color: color),
        Row(
          spacing: 16,
          children: [
            Expanded(
              child: BodyFigure.exercise(exercise, color: color, height: 200),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: _names(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _figure(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      BodyFigure.exercise(exercise, color: color, height: height),
      const SizedBox(height: 4),
      ..._names(context),
    ],
  );

  List<Widget> _names(BuildContext context) => [
    _row(context, 'Main', exercise.main, color),
    if (exercise.helping.isNotEmpty)
      _row(context, 'Helping', exercise.helping, helpingColor(color)),
  ];

  Widget _row(
    BuildContext context,
    String title,
    List<BodyMuscle> muscles,
    Color color,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: CircleAvatar(radius: 10, backgroundColor: color),
      ),
      Expanded(
        child: Text.rich(
          TextSpan(
            text: '$title ',
            style: const TextStyle(color: GymColors.muted),
            children: [
              TextSpan(
                text: muscleList(muscles, sentence: true),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: GymColors.ink,
                ),
              ),
            ],
          ),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    ],
  );
}

/// The best set ever, on a slab in the color of its workout.
class _BestSet extends StatelessWidget {
  const _BestSet({required this.log});

  final ExerciseLog log;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: log.color.onFill,
    );
    return Material(
      color: log.color.fill,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => SessionScreen.open(context, log.sessionId),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 16, 26, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text('Best set', style: style),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  shortSetText(log.best),
                  style: displayStyle(36, color: log.color.onFill),
                ),
              ),
              Text(dateText(log.start), style: style),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.log});

  final ExerciseLog log;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => SessionScreen.open(context, log.sessionId),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        spacing: 14,
        children: [
          Plate(color: log.color, size: 44),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateText(log.start),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _sets(log.sets),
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

  /// "80 kg × 8, 8, 7", with a line for each weight in a row.
  static String _sets(List<LoggedSet> sets) {
    final lines = <(double, List<int>)>[];
    for (final s in sets) {
      if (lines.isEmpty || lines.last.$1 != s.kg) lines.add((s.kg, []));
      lines.last.$2.add(s.reps);
    }
    return [
      for (final (kg, reps) in lines)
        kg == 0
            ? '${reps.join(', ')} ${reps.length == 1 && reps[0] == 1 ? 'rep' : 'reps'}'
            : '${kgText(kg)} kg × ${reps.join(', ')}',
    ].join('\n');
  }
}
