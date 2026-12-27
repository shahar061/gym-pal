import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/session_controller.dart';
import '../models/exercise.dart';
import '../models/session.dart';
import '../models/training.dart';
import '../pro_scope.dart';
import '../program_scope.dart';
import '../session_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/body_figure.dart';
import 'next_time_screen.dart';
import 'pro_preview_screen.dart';

/// The muscles you just trained and your best set of each exercise.
class DoneScreen extends StatelessWidget {
  const DoneScreen({super.key, required this.finished});

  final FinishedWorkout finished;

  @override
  Widget build(BuildContext context) {
    final session = finished.session;
    final color = session.color;
    final minutes = math.max(1, session.summary.length.inMinutes);
    final program = ProgramScope.of(context);
    final work = musclesTrained([
      for (final e in session.exercises)
        if (program.exercise(e.exerciseId) case final exercise?)
          (exercise: exercise, sets: e.logged.length, color: color),
    ]);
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
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${session.workoutName}, done',
                        style: displayStyle(
                          session.workoutName.length > 10 ? 34 : 46,
                          color: color.onFill,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${count(session.loggedCount, 'set')} in '
                        '${count(minutes, 'minute')}',
                        style: row.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 18),
                      if (work.isNotEmpty) ...[
                        BodyFigure.onColor(work, color: color, height: 326),
                        const SizedBox(height: 18),
                        _muscles(work, row),
                        const SizedBox(height: 16),
                      ],
                      for (final e in session.exercises)
                        if (LoggedSet.best(e.logged) case final best?)
                          _exercise(e, best, row),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    if (session.loggedCount > 0)
                      FilledButton(
                        style: secondaryButtonStyle(),
                        onPressed: () => _showNextTime(context),
                        child: const Text('See next time'),
                      ),
                    FilledButton(
                      onPressed: () => _done(context),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNextTime(BuildContext context) {
    final limited = ProScope.of(context).limited;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => limited
            ? ProPreviewScreen(finished: finished)
            : NextTimeScreen(finished: finished),
      ),
    );
  }

  /// Pro is offered once, after the very first workout.
  void _done(BuildContext context) {
    final first = SessionScope.of(context).history.length == 1;
    if (first && ProScope.of(context).limited) {
      if (finished.session.loggedCount > 0) return _showNextTime(context);
    }
    Navigator.of(context).pop();
  }

  /// Sets per muscle, and the ones that only helped.
  Widget _muscles(Map<BodyMuscle, MuscleWork> work, TextStyle style) {
    final helped = [
      for (final MapEntry(key: m, value: w) in work.entries)
        if (w.helpedOnly) m,
    ];
    return SizedBox(
      width: double.infinity,
      child: Column(
        spacing: 10,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 24,
            runSpacing: 10,
            children: [
              for (final MapEntry(key: m, value: w) in work.entries)
                if (!w.helpedOnly)
                  MergeSemantics(
                    child: Column(
                      children: [
                        Text(
                          count(w.sets, 'set'),
                          style: displayStyle(24, color: style.color!),
                        ),
                        Text(m.label, style: style.copyWith(fontSize: 16)),
                      ],
                    ),
                  ),
            ],
          ),
          if (helped.isNotEmpty)
            Text(
              '${muscleList(helped, sentence: true)} helped',
              textAlign: TextAlign.center,
              style: style.copyWith(fontSize: 16),
            ),
        ],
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
                Text(shortSetText(best), style: style),
              ],
            ),
            if (finished.progress(e) case final text?)
              Text(text, style: style.copyWith(fontSize: 16)),
          ],
        ),
      );
}
