import 'package:material_ui/material_ui.dart';

import 'data/program_controller.dart';

/// Gives every screen the [ProgramController] and rebuilds it on changes.
class ProgramScope extends InheritedNotifier<ProgramController> {
  const ProgramScope({
    super.key,
    required ProgramController controller,
    required super.child,
  }) : super(notifier: controller);

  static ProgramController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProgramScope>()!.notifier!;
}
