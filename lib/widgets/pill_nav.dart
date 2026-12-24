import 'package:material_ui/material_ui.dart';

import '../theme/gym_theme.dart';

/// Bottom tabs: the current one sits in a dark pill.
class PillNav extends StatelessWidget {
  const PillNav({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Row(
        spacing: 4,
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: Semantics(
                selected: i == selected,
                child: TextButton(
                  onPressed: () => onSelected(i),
                  style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    shape: const StadiumBorder(),
                    backgroundColor: i == selected ? GymColors.ink : null,
                    foregroundColor: i == selected
                        ? GymColors.white
                        : GymColors.muted,
                    textStyle: const TextStyle(
                      fontFamily: 'Onest',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
