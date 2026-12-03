import 'package:flutter/widgets.dart';

import 'order_controller.dart';

class OrderScope extends InheritedNotifier<OrderController> {
  const OrderScope({
    super.key,
    required OrderController controller,
    required super.child,
  }) : super(notifier: controller);

  static OrderController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<OrderScope>();
    assert(scope != null, 'No OrderScope found above this widget.');
    return scope!.notifier!;
  }

  static OrderController read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<OrderScope>();
    assert(element != null, 'No OrderScope found above this widget.');
    return (element!.widget as OrderScope).notifier!;
  }
}
