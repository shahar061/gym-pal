import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/session_controller.dart';
import '../models/next_weight.dart';
import '../models/session.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';

/// What to lift the next time this workout comes around.
class NextTimeScreen extends StatelessWidget {
  const NextTimeScreen({super.key, required this.finished});

  final FinishedWorkout finished;

  @override
  Widget build(BuildContext context) {
    final session = finished.session;
    final color = session.color;
    final style = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      height: 1.4,
      color: color.onFill,
    );
    return AnnotatedRegion(
      value: color.onFill == GymColors.white
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: color.fill,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${session.workoutName}, next time',
                        style: displayStyle(
                          session.workoutName.length > 10 ? 34 : 42,
                          color: color.onFill,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Ready for you when ${session.workoutName} comes '
                        'around again.',
                        style: style,
                      ),
                      const SizedBox(height: 16),
                      for (final e in session.exercises)
                        if (e.logged.isNotEmpty)
                          _exercise(e, finished.next(e), style),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _exercise(SessionExercise e, NextWeight? next, TextStyle style) {
    final small = style.copyWith(fontSize: 16);
    Widget row(List<Widget> children) => Wrap(
      // The right one goes below when it doesn't fit beside it.
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: children,
    );
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row([
              Text(e.name, style: style.copyWith(fontWeight: FontWeight.w600)),
              Text(
                next == null
                    ? 'Same again'
                    : next.kg == 0
                    ? count(next.reps, 'rep')
                    : '${kgText(next.kg)} kg',
                style: displayStyle(20, color: style.color!),
              ),
            ]),
            row([
              Text('Today ${setsText(e.logged)}', style: small),
              if (next != null) Text(_note(next), style: small),
            ]),
          ],
        ),
      ),
    );
  }

  static String _note(NextWeight next) => switch (next.step) {
    NextStep.more => '${kgText(next.change)} kg more',
    NextStep.less => '${kgText(next.change)} kg less',
    NextStep.same when next.kg == 0 => 'On every set',
    NextStep.same => 'Same, aim for ${next.reps}',
  };
}
