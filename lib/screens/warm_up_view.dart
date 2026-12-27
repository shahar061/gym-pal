import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../models/warm_up.dart';
import '../session_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/barbell.dart';
import '../widgets/counts.dart';
import 'train_screen.dart';

/// The lighter sets before the first set of a barbell exercise.
class WarmUpView extends StatelessWidget {
  const WarmUpView({
    super.key,
    required this.exercise,
    required this.sets,
    required this.done,
    required this.color,
    required this.onFinish,
    required this.onChangeExercise,
  });

  final SessionExercise exercise;
  final List<WarmUpSet> sets;

  /// How many of [sets] are behind you.
  final int done;
  final PlateColor color;
  final VoidCallback onFinish;
  final VoidCallback onChangeExercise;

  @override
  Widget build(BuildContext context) {
    final sessions = SessionScope.of(context);
    final ink = color.onFill;
    final body = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: ink,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TrainHeader(
          label: 'Warm-up ${done + 1} of ${sets.length}',
          color: ink,
          onFinish: onFinish,
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExerciseButton(
                  name: exercise.name,
                  size: 32,
                  color: ink,
                  onTap: onChangeExercise,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                  child: Text(
                    'Then ${count(exercise.sets, 'set')} at '
                    '${kgText(sessions.suggestion(exercise).kg)} kg',
                    style: body,
                  ),
                ),
                for (final (i, set) in sets.indexed)
                  Padding(
                    padding: const EdgeInsets.only(left: 24, top: 20),
                    child: _set(i, set),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Warm-ups don’t count in your history',
                textAlign: TextAlign.center,
                style: body.copyWith(fontSize: 16),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: ink),
                onPressed: () => sessions.skipWarmUp(exercise),
                child: const Text('Skip warm-up'),
              ),
              FilledButton(
                style: bigButtonStyle,
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  sessions.warmUpSetDone(exercise);
                },
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _set(int i, WarmUpSet set) {
    final ink = color.onFill;
    return Opacity(
      opacity: i > done ? 0.62 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${kgText(set.kg)} kg × ${set.reps}',
                    style: displayStyle(27, color: ink),
                  ),
                ),
                if (i < done)
                  Icon(
                    Icons.check_rounded,
                    size: 28,
                    color: ink,
                    semanticLabel: 'Done',
                  ),
                if (i == done)
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: StadiumBorder(
                        side: BorderSide(color: ink, width: 2),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Text(
                        'Now',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Barbell(kg: set.kg, color: color, height: 72, showNote: false),
        ],
      ),
    );
  }
}
