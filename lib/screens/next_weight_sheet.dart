import 'package:material_ui/material_ui.dart';

import '../models/next_weight.dart';
import '../models/session.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/form_sheet.dart';

/// Explains the suggested weight. Returns true to use it, false to repeat last
/// time's and null when closed.
Future<bool?> showNextWeight(
  BuildContext context,
  SessionExercise exercise,
  NextWeight next,
) => showFormSheet<bool>(
  context,
  Builder(
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          next.kg == 0
              ? 'Why ${count(next.reps, 'rep')}?'
              : 'Why ${kgText(next.kg)} kg?',
          style: displayStyle(28),
        ),
        const SizedBox(height: 10),
        Text(
          nextWeightReason(exercise, next),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 18),
        Text('Last time', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final set in next.from)
              DecoratedBox(
                decoration: const ShapeDecoration(
                  color: GymColors.white,
                  shape: StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Text(
                    shortSetText(set),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (next.step == NextStep.same)
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          )
        else ...[
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Use ${kgText(next.kg)} kg'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            style: secondaryButtonStyle(),
            onPressed: () => Navigator.pop(context, false),
            child: Text('Stay at ${kgText(next.lastKg)} kg'),
          ),
        ],
      ],
    ),
  ),
);

/// Why the weight goes up, stays or goes down.
String nextWeightReason(SessionExercise e, NextWeight next) {
  final change = '${kgText(next.change)} kg';
  final most = count(e.maxReps, 'rep');
  final sets = e.sets == 1 ? 'your set' : 'all ${e.sets} sets';
  return switch (next.step) {
    NextStep.more =>
      'Last time you reached $most on $sets, the most you planned. So add '
          '$change${e.minReps == e.maxReps ? '.' : ' and build up from '
                    '${count(e.minReps, 'rep')} again.'}',
    NextStep.less =>
      'You didn’t reach ${count(e.minReps, 'rep')} on every set, two workouts '
          'in a row. Take $change off and build up again.',
    NextStep.same when next.reachedAll =>
      'You reached $most on $sets. To make it harder, plan more reps or add '
          'weight.',
    NextStep.same =>
      'You haven’t reached $most on $sets yet. '
          '${next.kg == 0 ? 'A' : 'Keep the weight and a'}im for '
          '${count(next.reps, 'rep')} on every set.',
  };
}
