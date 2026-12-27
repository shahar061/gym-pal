import 'package:material_ui/material_ui.dart';

import '../theme/gym_theme.dart';

/// Opens [child] in a bottom sheet that stays above the keyboard.
Future<T?> showFormSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: child,
          ),
        ),
      ),
    );

/// A titled form that opens with a name field and ends with its main button.
class NameForm extends StatefulWidget {
  const NameForm({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    this.initialName = '',
    this.hint,
    this.children = const [],
    this.secondary,
    this.destructive,
  });

  final String title;
  final String submitLabel;

  /// Called with the trimmed name, which is never empty.
  final ValueChanged<String> onSubmit;
  final String initialName;
  final String? hint;

  /// More fields, between the name and the button.
  final List<Widget> children;

  /// Another way to go on, right below the main button.
  final Widget? secondary;

  /// A button below the others that removes what is being edited.
  final Widget? destructive;

  static const maxLength = 40;

  @override
  State<NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<NameForm> {
  late final _name = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isNotEmpty) widget.onSubmit(name);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.title, style: displayStyle(28)),
        const SizedBox(height: 18),
        TextField(
          controller: _name,
          autofocus: widget.initialName.isEmpty,
          maxLength: NameForm.maxLength,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          style: const TextStyle(fontSize: 18, color: GymColors.ink),
          decoration: InputDecoration(hintText: widget.hint, counterText: ''),
          onSubmitted: (_) => _submit(),
        ),
        ...widget.children,
        const SizedBox(height: 24),
        ValueListenableBuilder(
          valueListenable: _name,
          builder: (context, value, _) => FilledButton(
            onPressed: value.text.trim().isEmpty ? null : _submit,
            child: Text(widget.submitLabel),
          ),
        ),
        if (widget.secondary case final button?) ...[
          const SizedBox(height: 8),
          button,
        ],
        if (widget.destructive case final button?) ...[
          const SizedBox(height: 8),
          button,
        ],
      ],
    );
  }
}

/// A heading above a group of choices in a form.
class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// A pill that is dark while selected.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 17),
        minimumSize: const Size(48, 48),
        shape: const StadiumBorder(),
        backgroundColor: selected ? GymColors.ink : GymColors.white,
        foregroundColor: selected ? GymColors.white : GymColors.ink,
        textStyle: const TextStyle(
          fontFamily: 'Onest',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(label),
    ),
  );
}
