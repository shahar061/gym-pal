import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/program.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/message_view.dart';
import '../widgets/plate.dart';

/// The next workout as one big plate, with the ones after it below.
class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.program,
    required this.onOpenProgram,
  });

  final Program? program;
  final VoidCallback onOpenProgram;

  @override
  Widget build(BuildContext context) {
    final workouts = program?.workouts ?? const [];
    final next = workouts.where((w) => w.exercises.isNotEmpty).firstOrNull;
    if (next == null) {
      return MessageView(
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
    final later = workouts
        .where((w) => w != next && w.exercises.isNotEmpty)
        .take(2)
        .toList();
    // To the nearest 5 minutes, but never "about 0".
    final minutes = math.max(
      5,
      (next.estimatedLength.inMinutes / 5).round() * 5,
    );
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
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
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(next.name, style: displayStyle(76)),
              ),
              const SizedBox(height: 6),
              Text(
                '${workoutCounts(next)}, about $minutes minutes',
                style: text.bodyLarge,
              ),
              const SizedBox(height: 24),
              Center(
                child: _StartPlate(workout: next, size: plateSize),
              ),
              if (later.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text('Up next', style: text.titleSmall),
                const SizedBox(height: 12),
                Row(
                  spacing: 12,
                  children: [
                    for (final w in later) Expanded(child: _UpNext(workout: w)),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StartPlate extends StatelessWidget {
  const _StartPlate({required this.workout, required this.size});

  final Workout workout;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Start ${workout.name}',
      excludeSemantics: true,
      onTap: () => _start(context),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _start(context),
          child: Plate(
            color: workout.color,
            size: size,
            hubColor: GymColors.ink,
            hubFraction: 0.36,
            rimLabels: [for (final e in workout.exercises) e.exercise.name],
            child: Text(
              'Start',
              textScaler: TextScaler.noScaling,
              style: displayStyle(size * 0.079, color: GymColors.white),
            ),
          ),
        ),
      ),
    );
  }

  // Logging is built in phase 3.
  void _start(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Logging a workout is not built yet.')),
      );
  }
}

class _UpNext extends StatelessWidget {
  const _UpNext({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}
