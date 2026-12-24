import 'package:material_ui/material_ui.dart';

import '../models/program.dart';
import '../theme/gym_theme.dart';
import '../widgets/form_sheet.dart';
import '../widgets/plate.dart';

typedef WorkoutDetails = ({String name, PlateColor color});

/// Asks for a workout's name and plate color. Null when dismissed.
Future<WorkoutDetails?> showWorkoutForm(
  BuildContext context, {
  required PlateColor color,
  Workout? existing,
  VoidCallback? onDelete,
}) => showFormSheet<WorkoutDetails>(
  context,
  _WorkoutForm(color: color, existing: existing, onDelete: onDelete),
);

class _WorkoutForm extends StatefulWidget {
  const _WorkoutForm({
    required this.color,
    required this.existing,
    required this.onDelete,
  });

  final PlateColor color;
  final Workout? existing;
  final VoidCallback? onDelete;

  @override
  State<_WorkoutForm> createState() => _WorkoutFormState();
}

class _WorkoutFormState extends State<_WorkoutForm> {
  late PlateColor _color = widget.color;

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return NameForm(
      title: existing == null ? 'New workout' : 'Edit workout',
      submitLabel: existing == null ? 'Add workout' : 'Save',
      initialName: existing?.name ?? '',
      hint: 'Name, like Push or Upper body',
      onSubmit: (name) => Navigator.pop(context, (name: name, color: _color)),
      destructive: widget.onDelete == null
          ? null
          : TextButton(
              style: TextButton.styleFrom(foregroundColor: GymColors.redText),
              onPressed: () {
                Navigator.pop(context);
                widget.onDelete!();
              },
              child: const Text('Delete workout'),
            ),
      children: [
        const FormLabel('Plate color'),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final color in PlateColor.values)
              Semantics(
                button: true,
                selected: color == _color,
                label: color.label,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _color = color),
                  child: Plate(
                    color: color,
                    size: 60,
                    hubFraction: color == _color ? 0.5 : 0.2,
                    child: color == _color
                        ? const Icon(Icons.check_rounded, color: GymColors.ink)
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
