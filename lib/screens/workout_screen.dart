import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/program_controller.dart';
import '../models/exercise.dart';
import '../models/program.dart';
import '../program_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/loaded_bar.dart';
import 'exercise_pool_screen.dart';
import 'workout_form.dart';

/// Edits one workout: its exercises, their order, sets, reps and rest.
class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  /// The exercise whose sets, reps and rest are showing.
  String? _openId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _openId ??= ProgramScope.of(context)
        .workout(widget.workoutId)
        ?.exercises
        .firstOrNull
        ?.id;
  }

  @override
  Widget build(BuildContext context) {
    final controller = ProgramScope.of(context);
    final workout = controller.workout(widget.workoutId);
    // Deleted: this screen is already on its way out.
    if (workout == null) return const Scaffold();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: workout.color.onFill == GymColors.white
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Column(
          children: [
            _Header(
              workout: workout,
              onEdit: () => _editWorkout(controller, workout),
            ),
            Expanded(child: _exercises(controller, workout)),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _addExercises(controller, workout),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add exercise'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _exercises(ProgramController controller, Workout workout) {
    if (workout.exercises.isEmpty) {
      return Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Add the exercises you do in this workout. You can set the sets, '
            'reps and rest for each one here.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      buildDefaultDragHandles: false,
      itemCount: workout.exercises.length,
      onReorderItem: (from, to) =>
          controller.moveExercise(workout.id, from, to),
      proxyDecorator: (child, _, _) => Material(
        color: GymColors.white,
        borderRadius: BorderRadius.circular(22),
        child: child,
      ),
      itemBuilder: (context, i) {
        final planned = workout.exercises[i];
        return _ExerciseTile(
          key: ValueKey(planned.id),
          index: i,
          planned: planned,
          open: planned.id == _openId,
          onToggle: () =>
              setState(() => _openId = planned.id == _openId ? '' : planned.id),
          onChanged: (e) => controller.updateExercise(workout.id, e),
          onRemove: () => _remove(controller, workout, i),
        );
      },
    );
  }

  Future<void> _addExercises(
    ProgramController controller,
    Workout workout,
  ) async {
    final picked = await Navigator.of(context).push(
      MaterialPageRoute<List<Exercise>>(
        builder: (_) => ExercisePoolScreen(workoutName: workout.name),
      ),
    );
    if (picked == null || picked.isEmpty || !mounted) return;
    controller.addExercises(workout.id, picked);
  }

  Future<void> _editWorkout(
    ProgramController controller,
    Workout workout,
  ) async {
    final details = await showWorkoutForm(
      context,
      color: workout.color,
      existing: workout,
      onDelete: () => _delete(controller, workout),
    );
    if (details == null) return;
    controller.updateWorkout(
      workout.id,
      name: details.name,
      color: details.color,
    );
  }

  void _delete(ProgramController controller, Workout workout) {
    final index = controller.program!.workouts.indexWhere(
      (w) => w.id == workout.id,
    );
    final programId = controller.program!.id;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    controller.deleteWorkout(workout.id);
    _offerUndo(messenger, '${workout.name} deleted', () {
      if (controller.program?.id == programId) {
        controller.insertWorkout(index, workout);
      }
    });
  }

  void _remove(ProgramController controller, Workout workout, int index) {
    final removed = workout.exercises[index];
    controller.removeExercise(workout.id, removed.id);
    _offerUndo(
      ScaffoldMessenger.of(context),
      '${removed.exercise.name} removed',
      () {
        if (controller.workout(workout.id) != null) {
          controller.insertExercise(workout.id, index, removed);
        }
      },
    );
  }

  void _offerUndo(
    ScaffoldMessengerState messenger,
    String message,
    VoidCallback undo,
  ) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(label: 'Undo', onPressed: undo),
        ),
      );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.workout, required this.onEdit});

  final Workout workout;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final onFill = workout.color.onFill;
    return ColoredBox(
      color: workout.color.fill,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BackButton(color: onFill),
                  IconButton(
                    tooltip: 'Edit workout',
                    onPressed: onEdit,
                    icon: Icon(Icons.edit_rounded, color: onFill),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                child: Text(
                  workout.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    workout.name.length > 10 ? 34 : 56,
                    color: onFill,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One exercise. Tapping it opens the steppers.
class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({
    super.key,
    required this.index,
    required this.planned,
    required this.open,
    required this.onToggle,
    required this.onChanged,
    required this.onRemove,
  });

  static const _restStep = Duration(seconds: 15);

  final int index;
  final PlannedExercise planned;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<PlannedExercise> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final name = planned.exercise.name;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: open ? GymColors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    expanded: open,
                    child: InkWell(
                      onTap: onToggle,
                      child: Container(
                        alignment: Alignment.centerLeft,
                        constraints: const BoxConstraints(minHeight: 70),
                        padding: const EdgeInsets.fromLTRB(18, 10, 0, 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (!open)
                              Text(
                                planSummary(planned),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: GymColors.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                DragHandle(index: index, label: 'Move $name'),
              ],
            ),
            if (open)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Stepper(
                      label: 'Sets',
                      value: '${planned.sets}',
                      onLess: planned.sets > 1
                          ? () => onChanged(
                              planned.copyWith(sets: planned.sets - 1),
                            )
                          : null,
                      onMore: planned.sets < PlannedExercise.maxSets
                          ? () => onChanged(
                              planned.copyWith(sets: planned.sets + 1),
                            )
                          : null,
                    ),
                    _Stepper(
                      label: 'Reps, at least',
                      value: '${planned.minReps}',
                      onLess: planned.minReps > 1
                          ? () => _setMin(planned.minReps - 1)
                          : null,
                      onMore: planned.minReps < PlannedExercise.repLimit
                          ? () => _setMin(planned.minReps + 1)
                          : null,
                    ),
                    _Stepper(
                      label: 'Reps, at most',
                      value: '${planned.maxReps}',
                      onLess: planned.maxReps > 1
                          ? () => _setMax(planned.maxReps - 1)
                          : null,
                      onMore: planned.maxReps < PlannedExercise.repLimit
                          ? () => _setMax(planned.maxReps + 1)
                          : null,
                    ),
                    _Stepper(
                      label: 'Rest',
                      value: planned.rest == Duration.zero
                          ? 'None'
                          : clockTime(planned.rest),
                      onLess: planned.rest > Duration.zero
                          ? () => onChanged(
                              planned.copyWith(rest: planned.rest - _restStep),
                            )
                          : null,
                      onMore: planned.rest < PlannedExercise.maxRest
                          ? () => onChanged(
                              planned.copyWith(rest: planned.rest + _restStep),
                            )
                          : null,
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: GymColors.redText,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: onRemove,
                      child: const Text('Remove exercise'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Each end of the rep range pushes the other along instead of crossing it.
  void _setMin(int reps) => onChanged(
    planned.copyWith(minReps: reps, maxReps: math.max(reps, planned.maxReps)),
  );

  void _setMax(int reps) => onChanged(
    planned.copyWith(maxReps: reps, minReps: math.min(reps, planned.minReps)),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onLess,
    required this.onMore,
  });

  final String label;
  final String value;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
      IconButton(
        tooltip: '$label: less',
        onPressed: onLess,
        color: GymColors.ink,
        icon: const Icon(Icons.remove_rounded),
      ),
      SizedBox(
        width: 70,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: displayStyle(20)),
        ),
      ),
      IconButton(
        tooltip: '$label: more',
        onPressed: onMore,
        color: GymColors.ink,
        icon: const Icon(Icons.add_rounded),
      ),
    ],
  );
}
