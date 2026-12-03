import 'package:flutter/widgets.dart';

import 'community_controller.dart';

class CommunityScope extends InheritedNotifier<CommunityController> {
  const CommunityScope({
    super.key,
    required CommunityController controller,
    required super.child,
  }) : super(notifier: controller);

  static CommunityController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CommunityScope>();
    assert(scope != null, 'No CommunityScope found above this widget.');
    return scope!.notifier!;
  }

  static CommunityController read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<CommunityScope>();
    assert(element != null, 'No CommunityScope found above this widget.');
    return (element!.widget as CommunityScope).notifier!;
  }
}
