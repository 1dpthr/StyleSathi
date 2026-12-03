import 'package:flutter/widgets.dart';

import 'marketplace_controller.dart';

class MarketplaceScope extends InheritedNotifier<MarketplaceController> {
  const MarketplaceScope({
    super.key,
    required MarketplaceController controller,
    required super.child,
  }) : super(notifier: controller);

  static MarketplaceController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<MarketplaceScope>();
    assert(scope != null, 'No MarketplaceScope found above this widget.');
    return scope!.notifier!;
  }

  static MarketplaceController read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<MarketplaceScope>();
    assert(element != null, 'No MarketplaceScope found above this widget.');
    return (element!.widget as MarketplaceScope).notifier!;
  }
}
