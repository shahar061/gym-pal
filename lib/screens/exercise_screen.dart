import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../program_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/dates.dart';
import '../widgets/history_loader.dart';
import '../widgets/plate.dart';
import '../widgets/progress_chart.dart';
import 'session_screen.dart';

/// How one exercise has moved over time.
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
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No sets left of this exercise.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : _history(context, history),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _history(BuildContext context, ExerciseHistory history) {
    final text = Theme.of(context).textTheme;
    final name = ProgramScope.of(context).nameOf(exerciseId) ?? history.name;
    final logs = history.logs;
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
                      Text(
                        name,
                        style: displayStyle(name.length > 14 ? 30 : 40),
                      ),
                      const SizedBox(height: 18),
                      _BestSet(log: history.best),
                      const SizedBox(height: 26),
                      Text(
                        history.bodyweight
                            ? 'Most reps, workout by workout'
                            : 'Heaviest set in kg, with its reps on the plate',
                        style: text.titleSmall,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                ProgressChart(
                  history: history,
                  onOpen: (log) => SessionScreen.open(context, log.sessionId),
                ),
                const SizedBox(height: 14),
              ],
            ),
    );
  }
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
