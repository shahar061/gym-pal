import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../theme/gym_theme.dart';
import '../widgets/form_sheet.dart';

typedef ExerciseDetails = ({String name, Muscle muscle, String equipment});

const _equipment = [
  'Barbell',
  'Dumbbells',
  'Cable',
  'Machine',
  'Bodyweight',
  'Other',
];

/// Asks about an exercise of the user's own. Null when dismissed. Editing an
/// existing one is what [onDelete] is for.
Future<ExerciseDetails?> showExerciseForm(
  BuildContext context, {
  required String name,
  required Muscle muscle,
  String equipment = 'Barbell',
  VoidCallback? onDelete,
}) => showFormSheet<ExerciseDetails>(
  context,
  _ExerciseForm(
    name: name,
    muscle: muscle,
    equipment: equipment,
    onDelete: onDelete,
  ),
);

class _ExerciseForm extends StatefulWidget {
  const _ExerciseForm({
    required this.name,
    required this.muscle,
    required this.equipment,
    required this.onDelete,
  });

  final String name;
  final Muscle muscle;
  final String equipment;
  final VoidCallback? onDelete;

  @override
  State<_ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<_ExerciseForm> {
  late Muscle _muscle = widget.muscle;
  late String _gear = widget.equipment;

  @override
  Widget build(BuildContext context) {
    final editing = widget.onDelete != null;
    return NameForm(
      title: editing ? 'Edit exercise' : 'New exercise',
      submitLabel: editing ? 'Save' : 'Create exercise',
      initialName: widget.name,
      hint: 'Exercise name',
      onSubmit: (name) => Navigator.pop(context, (
        name: name,
        muscle: _muscle,
        equipment: _gear,
      )),
      destructive: !editing
          ? null
          : TextButton(
              style: TextButton.styleFrom(foregroundColor: GymColors.redText),
              onPressed: () {
                Navigator.pop(context);
                widget.onDelete!();
              },
              child: const Text('Delete from the pool'),
            ),
      children: [
        const FormLabel('Muscle'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in Muscle.values)
              ChoicePill(
                label: m.label,
                selected: m == _muscle,
                onTap: () => setState(() => _muscle = m),
              ),
          ],
        ),
        const FormLabel('Equipment'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final gear in _equipment)
              ChoicePill(
                label: gear,
                selected: gear == _gear,
                onTap: () => setState(() => _gear = gear),
              ),
          ],
        ),
      ],
    );
  }
}
