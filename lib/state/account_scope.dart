import 'package:flutter/widgets.dart';

import 'account_controller.dart';

class AccountScope extends InheritedNotifier<AccountController> {
  const AccountScope({
    super.key,
    required AccountController controller,
    required super.child,
  }) : super(notifier: controller);

  static AccountController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AccountScope>();
    assert(scope != null, 'No AccountScope found above this widget.');
    return scope!.notifier!;
  }

  static AccountController read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<AccountScope>();
    assert(element != null, 'No AccountScope found above this widget.');
    return (element!.widget as AccountScope).notifier!;
  }
}
