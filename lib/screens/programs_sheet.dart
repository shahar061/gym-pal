import 'package:material_ui/material_ui.dart';

import '../models/program.dart';
import '../pro_scope.dart';
import '../program_scope.dart';
import '../session_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/dates.dart';
import '../widgets/form_sheet.dart';
import '../widgets/plate.dart';
import 'limit_sheet.dart';

/// Lists the programs, to switch to one or make another.
Future<void> showPrograms(BuildContext context) async {
  final create = await showFormSheet<bool>(context, const _Programs());
  if (create == null || !context.mounted) return;
  if (ProScope.of(context).limited) {
    final pro = await showLimit(context, ProLimit.programs);
    if (!pro || !context.mounted) return;
    // Pro opened the program that was tapped. The list has it now.
    if (!create) return showPrograms(context);
  }
  final controller = ProgramScope.of(context);
  await showFormSheet<void>(
    context,
    Builder(
      builder: (sheet) => NameForm(
        title: 'New program',
        submitLabel: 'Create program',
        hint: 'Name, like Upper lower',
        onSubmit: (name) {
          controller.createEmptyProgram(name: name);
          Navigator.pop(sheet);
        },
        secondary: FilledButton(
          style: secondaryButtonStyle(),
          onPressed: () {
            controller.createStarterProgram();
            Navigator.pop(sheet);
          },
          child: const Text('Start with push, pull, legs'),
        ),
      ),
    ),
  );
}

class _Programs extends StatelessWidget {
  const _Programs();

  @override
  Widget build(BuildContext context) {
    final controller = ProgramScope.of(context);
    final limited = ProScope.of(context).limited;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Your programs', style: displayStyle(28)),
        const SizedBox(height: 18),
        for (final p in controller.programs) ...[
          _ProgramTile(
            program: p,
            inUse: p.id == controller.program?.id,
            locked: limited && p.id != controller.program?.id,
            onTap: () {
              // They are kept, but only one is free to use.
              if (limited && p.id != controller.program?.id) {
                return Navigator.pop(context, false);
              }
              controller.useProgram(p.id);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New program'),
        ),
      ],
    );
  }
}

class _ProgramTile extends StatelessWidget {
  const _ProgramTile({
    required this.program,
    required this.inUse,
    required this.locked,
    required this.onTap,
  });

  final Program program;
  final bool inUse;
  final bool locked;
  final VoidCallback onTap;

  static const _plate = 34.0;
  static const _shift = 16.0;
  static const _maxPlates = 4;

  @override
  Widget build(BuildContext context) {
    final plates = program.workouts.take(_maxPlates);
    return MergeSemantics(
      child: Semantics(
        selected: inUse,
        button: true,
        child: Material(
          color: GymColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: inUse
                ? const BorderSide(color: GymColors.ink, width: 3)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                spacing: 14,
                children: [
                  SizedBox(
                    width: _plate + _shift * (_maxPlates - 1),
                    height: _plate,
                    child: Stack(
                      children: [
                        for (final (i, w) in plates.indexed)
                          Positioned(
                            left: _shift * i,
                            child: Plate(color: w.color, size: _plate),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          program.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _detail(context),
                          style: const TextStyle(
                            fontSize: 16,
                            color: GymColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (inUse)
                    const Icon(Icons.check_rounded, color: GymColors.ink),
                  if (locked)
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: GymColors.ink,
                      semanticLabel: 'Part of Pro',
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// "3 workouts, last on 3 December"
  String _detail(BuildContext context) {
    final workouts = program.workouts;
    if (workouts.isEmpty) return 'No workouts yet';
    final ids = {for (final w in workouts) w.id};
    final last = SessionScope.of(context).history
        .where((s) => ids.contains(s.workoutId))
        .firstOrNull;
    final when = inUse
        ? 'in use'
        : last == null
        ? 'never done'
        : 'last on ${dateText(last.start)}';
    return '${count(workouts.length, 'workout')}, $when';
  }
}
