import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/pro_controller.dart';
import '../data/program_controller.dart';
import '../models/program.dart';
import '../pro_scope.dart';
import '../program_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/form_sheet.dart';
import '../widgets/loaded_bar.dart';
import '../widgets/message_view.dart';
import 'limit_sheet.dart';
import 'programs_sheet.dart';
import 'workout_form.dart';
import 'workout_screen.dart';

class ProgramScreen extends StatelessWidget {
  const ProgramScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ProgramScope.of(context);
    final program = controller.program;
    if (program == null) {
      return MessageView(
        title: 'Build your program',
        message:
            'A program is a few workouts that repeat in order. Start from a '
            'ready-made one and change anything, or build yours from scratch.',
        actions: [
          FilledButton(
            onPressed: controller.createStarterProgram,
            child: const Text('Start with push, pull, legs'),
          ),
          FilledButton(
            style: secondaryButtonStyle(),
            onPressed: controller.createEmptyProgram,
            child: const Text('Start from scratch'),
          ),
        ],
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  label: '${program.name}, switch program',
                  excludeSemantics: true,
                  onTap: () => showPrograms(context),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => showPrograms(context),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        spacing: 6,
                        children: [
                          Flexible(
                            child: Text(program.name, style: displayStyle(31)),
                          ),
                          const Icon(Icons.expand_more_rounded, size: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Edit program',
                onPressed: () => _editProgram(context, controller, program),
                icon: const Icon(Icons.edit_rounded, color: GymColors.ink),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            program.workouts.isEmpty
                ? 'Load your first workout onto the bar.'
                : 'Runs in this order, then repeats',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 26),
          LoadedBar(
            workouts: program.workouts,
            onOpen: (w) => _openWorkout(context, w.id),
            onMove: controller.moveWorkout,
            onAdd: () => _addWorkout(context, controller),
          ),
        ],
      ),
    );
  }

  Future<void> _addWorkout(
    BuildContext context,
    ProgramController controller,
  ) async {
    if (ProScope.of(context).limited &&
        controller.program!.workouts.length >= ProController.freeWorkouts) {
      if (!await showLimit(context, ProLimit.workouts)) return;
      if (!context.mounted) return;
    }
    final details = await showWorkoutForm(
      context,
      color: controller.suggestedColor,
    );
    if (details == null) return;
    final id = controller.addWorkout(details.name, details.color);
    if (context.mounted) _openWorkout(context, id);
  }

  void _openWorkout(BuildContext context, String id) => unawaited(
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => WorkoutScreen(workoutId: id)),
    ),
  );

  void _editProgram(
    BuildContext context,
    ProgramController controller,
    Program program,
  ) => unawaited(
    showFormSheet<void>(
      context,
      Builder(
        builder: (sheet) => NameForm(
          title: 'Edit program',
          submitLabel: 'Save',
          initialName: program.name,
          onSubmit: (name) {
            controller.renameProgram(name);
            Navigator.pop(sheet);
          },
          destructive: TextButton(
            style: TextButton.styleFrom(foregroundColor: GymColors.redText),
            onPressed: () async {
              if (await _confirmDelete(sheet, controller) && sheet.mounted) {
                controller.deleteProgram();
                Navigator.pop(sheet);
              }
            },
            child: const Text('Delete program'),
          ),
        ),
      ),
    ),
  );

  Future<bool> _confirmDelete(
    BuildContext context,
    ProgramController controller,
  ) async {
    final [program, ...others] = controller.programs;
    final next = others.firstOrNull;
    return await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: Text('Delete ${program.name}?', style: displayStyle(22)),
            content: Text(
              'This deletes all its workouts. Exercises you created stay in the '
              'pool.${next == null ? '' : ' You switch to ${next.name}.'}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Keep it'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: GymColors.redText),
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Delete program'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
