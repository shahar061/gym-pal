import 'package:material_ui/material_ui.dart';

import 'data/account_controller.dart';

/// Gives every screen the [AccountController] and rebuilds it on changes.
class AccountScope extends InheritedNotifier<AccountController> {
  const AccountScope({
    super.key,
    required AccountController controller,
    required super.child,
  }) : super(notifier: controller);

  static AccountController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AccountScope>()!.notifier!;
}
