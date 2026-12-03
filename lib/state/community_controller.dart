import 'package:flutter/foundation.dart';

class ProductReviewEntry {
  ProductReviewEntry({
    required this.productId,
    required this.author,
    required this.rating,
    required this.comment,
    this.approved = false,
  });

  final String productId;
  final String author;
  final int rating;
  final String comment;
  bool approved;
}

class SupportMessage {
  SupportMessage({
    required this.text,
    required this.fromCustomer,
    required this.sentAt,
  });

  final String text;
  final bool fromCustomer;
  final DateTime sentAt;
}

class CommunityController extends ChangeNotifier {
  final List<ProductReviewEntry> _reviews = <ProductReviewEntry>[];
  final List<SupportMessage> _messages = <SupportMessage>[
    SupportMessage(
      text: 'Welcome to Style Sathi support. How can we help?',
      fromCustomer: false,
      sentAt: DateTime.now(),
    ),
  ];
  final List<String> _recentProductIds = <String>[];

  List<ProductReviewEntry> get reviews =>
      List<ProductReviewEntry>.unmodifiable(_reviews);
  List<SupportMessage> get messages =>
      List<SupportMessage>.unmodifiable(_messages);
  List<String> get recentProductIds =>
      List<String>.unmodifiable(_recentProductIds);

  void recordProductView(String productId) {
    _recentProductIds
      ..remove(productId)
      ..insert(0, productId);
    if (_recentProductIds.length > 12) {
      _recentProductIds.removeLast();
    }
    notifyListeners();
  }

  void submitReview({
    required String productId,
    required String author,
    required int rating,
    required String comment,
  }) {
    _reviews.add(
      ProductReviewEntry(
        productId: productId,
        author: author,
        rating: rating.clamp(1, 5),
        comment: comment.trim(),
      ),
    );
    notifyListeners();
  }

  void moderateReview(ProductReviewEntry review, bool approve) {
    review.approved = approve;
    if (!approve) {
      _reviews.remove(review);
    }
    notifyListeners();
  }

  void sendSupportMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _messages.add(
      SupportMessage(text: trimmed, fromCustomer: true, sentAt: DateTime.now()),
    );
    _messages.add(
      SupportMessage(
        text: 'Your message was received. A support teammate will review it.',
        fromCustomer: false,
        sentAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }
}
