import 'package:flutter_test/flutter_test.dart';
import 'package:customer_app/state/community_controller.dart';

void main() {
  group('CommunityController', () {
    test('tracks recent products without duplicates', () {
      final controller = CommunityController();

      controller
        ..recordProductView('one')
        ..recordProductView('two')
        ..recordProductView('one');

      expect(controller.recentProductIds, <String>['one', 'two']);
    });

    test('submits and approves a review', () {
      final controller = CommunityController();

      controller.submitReview(
        productId: 'shoe',
        author: 'Customer',
        rating: 5,
        comment: 'Great fit',
      );
      final review = controller.reviews.single;
      expect(review.approved, isFalse);

      controller.moderateReview(review, true);
      expect(controller.reviews.single.approved, isTrue);
    });

    test('adds a customer support message and local response', () {
      final controller = CommunityController();
      final initialCount = controller.messages.length;

      controller.sendSupportMessage('Where is my order?');

      expect(controller.messages.length, initialCount + 2);
      expect(controller.messages[initialCount].fromCustomer, isTrue);
      expect(controller.messages.last.fromCustomer, isFalse);
    });
  });
}
