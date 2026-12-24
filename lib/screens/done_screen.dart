import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/session_controller.dart';
import '../models/session.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/plate.dart';

/// What you just lifted, best set by best set.
class DoneScreen extends StatelessWidget {
  const DoneScreen({super.key, required this.finished});

  final FinishedWorkout finished;

  @override
  Widget build(BuildContext context) {
    final session = finished.session;
    final color = session.color;
    final minutes = math.max(1, session.summary.length.inMinutes);
    final row = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: color.onFill,
    );
    return AnnotatedRegion(
      value: color.onFill == GymColors.white
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: color.fill,
        body: Stack(
          children: [
            Positioned(
              right: -180,
              top: -130,
              child: Opacity(
                opacity: 0.5,
                child: Plate(color: color, size: 420, hubColor: color.fill),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 96, 24, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${session.workoutName}, done',
                            style: displayStyle(
                              session.workoutName.length > 10 ? 40 : 60,
                              color: color.onFill,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            '${count(session.loggedCount, 'set')} in '
                            '${count(minutes, 'minute')}',
                            style: row.copyWith(fontSize: 20),
                          ),
                          const SizedBox(height: 20),
                          for (final e in session.exercises)
                            if (LoggedSet.best(e.logged) case final best?)
                              _exercise(e, best, row),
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
          ],
        ),
      ),
    );
  }

  Widget _exercise(SessionExercise e, LoggedSet best, TextStyle style) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            // The numbers go below the name when they don't fit beside it.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(
                  e.name,
                  style: style.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  best.kg == 0
                      ? count(best.reps, 'rep')
                      : '${kgText(best.kg)} kg × ${best.reps}',
                  style: style,
                ),
              ],
            ),
            if (finished.progress(e) case final text?)
              Text(text, style: style.copyWith(fontSize: 16)),
          ],
        ),
      );
}
