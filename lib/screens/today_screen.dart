import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/session_controller.dart';
import '../models/program.dart';
import '../models/session.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/message_view.dart';
import '../widgets/plate.dart';

/// The next workout as one big plate, with the ones after it below.
class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.program,
    required this.sessions,
    required this.onStart,
    required this.onResume,
    required this.onOpenProgram,
    this.corner,
  });

  final Program? program;
  final SessionController sessions;
  final ValueChanged<Workout> onStart;
  final VoidCallback onResume;
  final VoidCallback onOpenProgram;

  /// A button in the top right corner.
  final Widget? corner;

  @override
  Widget build(BuildContext context) {
    if (sessions.active case final active?) return _resume(context, active);
    final workouts = program?.workouts ?? const [];
    final upcoming = sessions.upcoming(program);
    final next = upcoming.firstOrNull;
    if (next == null) {
      return MessageView(
        corner: corner,
        title: 'Nothing to lift yet',
        message: workouts.isEmpty
            ? 'Build a program and your next workout shows up here.'
            : 'Add exercises to a workout and it shows up here.',
        actions: [
          FilledButton(
            onPressed: onOpenProgram,
            child: Text(
              workouts.isEmpty ? 'Build your program' : 'Open your program',
            ),
          ),
        ],
      );
    }
    final later = upcoming.skip(1).take(2).toList();
    // To the nearest 5 minutes, but never "about 0".
    final minutes = math.max(
      5,
      (next.estimatedLength.inMinutes / 5).round() * 5,
    );
    return _layout(
      context,
      title: next.name,
      detail: '${workoutCounts(next)}, about $minutes minutes',
      plate: (size) => _StartPlate(
        action: 'Start',
        name: next.name,
        color: next.color,
        rimLabels: [for (final e in next.exercises) e.exercise.name],
        size: size,
        onTap: () => onStart(next),
      ),
      below: [
        if (later.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text('Up next', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 12),
          Row(
            spacing: 12,
            children: [
              for (final w in later)
                Expanded(
                  child: _UpNext(
                    workout: w,
                    onTap: () => sessions.choose(w.id),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _resume(BuildContext context, Session active) => _layout(
    context,
    title: active.workoutName,
    detail:
        '${active.loggedCount} of ${count(active.plannedCount, 'set')} logged',
    plate: (size) => _StartPlate(
      action: 'Resume',
      name: active.workoutName,
      color: active.color,
      rimLabels: [for (final e in active.exercises) e.name],
      size: size,
      onTap: onResume,
    ),
  );

  Widget _layout(
    BuildContext context, {
    required String title,
    required String detail,
    required Widget Function(double size) plate,
    List<Widget> below = const [],
  }) => LayoutBuilder(
    builder: (context, box) {
      // Leave room for the title and "Up next" on short phones.
      final plateSize = math
          .min(box.maxWidth - 36, box.maxHeight * 0.52)
          .clamp(200.0, 420.0);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(title, style: displayStyle(76)),
                  ),
                ),
                ?corner,
              ],
            ),
            const SizedBox(height: 6),
            Text(detail, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 24),
            Center(child: plate(plateSize)),
            ...below,
          ],
        ),
      );
    },
  );
}

class _StartPlate extends StatelessWidget {
  const _StartPlate({
    required this.action,
    required this.name,
    required this.color,
    required this.rimLabels,
    required this.size,
    required this.onTap,
  });

  /// "Start" or "Resume".
  final String action;
  final String name;
  final PlateColor color;
  final List<String> rimLabels;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$action $name',
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Plate(
          color: color,
          size: size,
          hubColor: GymColors.ink,
          hubFraction: 0.36,
          rimLabels: rimLabels,
          child: Text(
            action,
            textScaler: TextScaler.noScaling,
            style: displayStyle(
              size * (action.length > 5 ? 0.06 : 0.079),
              color: GymColors.white,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Tap it to do this workout today instead.
class _UpNext extends StatelessWidget {
  const _UpNext({required this.workout, required this.onTap});

  final Workout workout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Do ${workout.name} today instead',
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      borderRadius: BorderRadius.circular(36),
      onTap: onTap,
      child: Row(
        spacing: 14,
        children: [
          Plate(color: workout.color, size: 72),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(workout.name, style: displayStyle(24)),
            ),
          ),
        ],
      ),
    ),
  );
}
