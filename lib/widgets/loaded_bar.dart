import 'package:material_ui/material_ui.dart';

import '../models/program.dart';
import '../theme/gym_theme.dart';
import 'counts.dart';

/// A program drawn as an upright bar with one slab per workout.
class LoadedBar extends StatelessWidget {
  const LoadedBar({super.key, required this.workouts});

  final List<Workout> workouts;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Positioned(
          top: 0,
          bottom: 0,
          child: SizedBox(
            width: 22,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: GymColors.steel,
                borderRadius: BorderRadius.all(Radius.circular(11)),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 22),
          child: Column(
            spacing: 14,
            children: [for (final w in workouts) _Slab(workout: w)],
          ),
        ),
      ],
    );
  }
}

class _Slab extends StatelessWidget {
  const _Slab({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final color = workout.color;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 124),
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
      decoration: BoxDecoration(
        color: color.fill,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(workout.name, style: displayStyle(36, color: color.onFill)),
          Text(
            workoutCounts(workout),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: color.onFill,
            ),
          ),
        ],
      ),
    );
  }
}
