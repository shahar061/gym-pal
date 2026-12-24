import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/form_sheet.dart';

typedef SetValues = ({double kg, int reps});

/// Asks for a weight and reps by keyboard. Returns null when closed.
Future<SetValues?> showSetForm(
  BuildContext context, {
  required String title,
  required String submitLabel,
  required SetValues initial,
  bool startAtReps = false,
  VoidCallback? onDelete,
}) => showFormSheet<SetValues>(
  context,
  _SetForm(
    title: title,
    submitLabel: submitLabel,
    initial: initial,
    startAtReps: startAtReps,
    onDelete: onDelete,
  ),
);

class _SetForm extends StatefulWidget {
  const _SetForm({
    required this.title,
    required this.submitLabel,
    required this.initial,
    required this.startAtReps,
    this.onDelete,
  });

  final String title;
  final String submitLabel;
  final SetValues initial;
  final bool startAtReps;
  final VoidCallback? onDelete;

  @override
  State<_SetForm> createState() => _SetFormState();
}

class _SetFormState extends State<_SetForm> {
  late final _kg = _selected(kgText(widget.initial.kg));
  late final _reps = _selected('${widget.initial.reps}');

  /// Everything is selected, so typing replaces it.
  static TextEditingController _selected(String text) =>
      TextEditingController.fromValue(
        TextEditingValue(
          text: text,
          selection: TextSelection(baseOffset: 0, extentOffset: text.length),
        ),
      );

  @override
  void dispose() {
    _kg.dispose();
    _reps.dispose();
    super.dispose();
  }

  /// Null while what is typed is not a set.
  SetValues? get _values {
    // Some keyboards only have a comma.
    final kg = double.tryParse(_kg.text.replaceAll(',', '.'));
    final reps = int.tryParse(_reps.text);
    if (kg == null || kg < 0 || kg > LoggedSet.maxKg) return null;
    if (reps == null || reps < 1 || reps > LoggedSet.maxReps) return null;
    return (kg: (kg * 100).round() / 100, reps: reps);
  }

  void _submit() {
    if (_values case final values?) Navigator.of(context).pop(values);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(widget.title, style: displayStyle(28)),
      const FormLabel('Weight in kg'),
      TextField(
        key: const ValueKey('kg'),
        controller: _kg,
        autofocus: !widget.startAtReps,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
          LengthLimitingTextInputFormatter(6),
        ],
        textInputAction: TextInputAction.next,
        style: const TextStyle(fontSize: 18, color: GymColors.ink),
      ),
      const FormLabel('Reps'),
      TextField(
        key: const ValueKey('reps'),
        controller: _reps,
        autofocus: widget.startAtReps,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        style: const TextStyle(fontSize: 18, color: GymColors.ink),
      ),
      const SizedBox(height: 24),
      ListenableBuilder(
        listenable: Listenable.merge([_kg, _reps]),
        builder: (context, _) => FilledButton(
          onPressed: _values == null ? null : _submit,
          child: Text(widget.submitLabel),
        ),
      ),
      if (widget.onDelete case final onDelete?) ...[
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: GymColors.redText),
          onPressed: () {
            Navigator.of(context).pop();
            onDelete();
          },
          child: const Text('Delete set'),
        ),
      ],
    ],
  );
}
