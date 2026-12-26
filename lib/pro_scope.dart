import 'package:material_ui/material_ui.dart';

import 'data/pro_controller.dart';

/// Gives every screen the [ProController] and rebuilds it on changes.
class ProScope extends InheritedNotifier<ProController> {
  const ProScope({
    super.key,
    required ProController controller,
    required super.child,
  }) : super(notifier: controller);

  static ProController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProScope>()!.notifier!;
}
