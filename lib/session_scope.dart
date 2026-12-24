import 'package:material_ui/material_ui.dart';

import 'data/session_controller.dart';

/// Gives every screen the [SessionController] and rebuilds it on changes.
class SessionScope extends InheritedNotifier<SessionController> {
  const SessionScope({
    super.key,
    required SessionController controller,
    required super.child,
  }) : super(notifier: controller);

  static SessionController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}
