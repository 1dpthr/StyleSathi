import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import '../state/account_scope.dart';
import '../state/community_scope.dart';
import '../widgets/common.dart';
import '../widgets/product_cards.dart';

class ProductReviewsPage extends StatefulWidget {
  const ProductReviewsPage({super.key, required this.product});

  final Product product;

  @override
  State<ProductReviewsPage> createState() => _ProductReviewsPageState();
}

class _ProductReviewsPageState extends State<ProductReviewsPage> {
  final comment = TextEditingController();
  int rating = 5;

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final community = CommunityScope.of(context);
    final visible = community.reviews
        .where(
          (review) => review.productId == widget.product.id && review.approved,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Customer Reviews')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: <Widget>[
          Text(
            widget.product.name,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty) const Text('No approved customer reviews yet.'),
          for (final review in visible)
            Card(
              child: ListTile(
                title: Text(review.author),
                subtitle: Text(review.comment),
                trailing: Text('${review.rating} ★'),
              ),
            ),
          const Divider(height: 36),
          Text(
            'Write a Review',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          DropdownButton<int>(
            value: rating,
            items: List<DropdownMenuItem<int>>.generate(
              5,
              (index) => DropdownMenuItem(
                value: index + 1,
                child: Text('${index + 1} stars'),
              ),
            ),
            onChanged: (value) => setState(() => rating = value ?? rating),
          ),
          TextField(
            controller: comment,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Share your experience',
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              if (comment.text.trim().isEmpty) {
                return;
              }
              community.submitReview(
                productId: widget.product.id,
                author: AccountScope.read(context).profile.displayName,
                rating: rating,
                comment: comment.text,
              );
              comment.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Review submitted for moderation.'),
                ),
              );
            },
            child: const Text('Submit Review'),
          ),
        ],
      ),
    );
  }
}

class SupportChatPage extends StatefulWidget {
  const SupportChatPage({super.key});

  @override
  State<SupportChatPage> createState() => _SupportChatPageState();
}

class _SupportChatPageState extends State<SupportChatPage> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final community = CommunityScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Style Sathi Support')),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: community.messages.length,
              itemBuilder: (context, index) {
                final message = community.messages[index];
                return Align(
                  alignment: message.fromCustomer
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(message.text),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'Type a message',
                      ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: () {
                      community.sendSupportMessage(controller.text);
                      controller.clear();
                    },
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RecentlyViewedPage extends StatelessWidget {
  const RecentlyViewedPage({
    super.key,
    required this.repository,
    required this.onOpenProduct,
  });

  final ProductRepository repository;
  final ValueChanged<Product> onOpenProduct;

  @override
  Widget build(BuildContext context) {
    final ids = CommunityScope.of(context).recentProductIds;
    final products = ids
        .map(
          (id) =>
              repository.all.where((product) => product.id == id).firstOrNull,
        )
        .whereType<Product>()
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Recently Viewed')),
      body: products.isEmpty
          ? const EmptyState(
              icon: Icons.history,
              title: 'Nothing viewed yet',
              message: 'Products you open will appear here.',
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.66,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return ProductCard(
                  product: product,
                  onTap: () => onOpenProduct(product),
                );
              },
            ),
    );
  }
}

class AdminReviewModerationPage extends StatelessWidget {
  const AdminReviewModerationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final community = CommunityScope.of(context);
    final pending = community.reviews
        .where((review) => !review.approved)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Review Moderation')),
      body: pending.isEmpty
          ? const EmptyState(
              icon: Icons.rate_review_outlined,
              title: 'No reviews pending',
              message: 'New customer reviews will appear here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pending.length,
              itemBuilder: (context, index) {
                final review = pending[index];
                return Card(
                  child: ListTile(
                    title: Text('${review.author} • ${review.rating} ★'),
                    subtitle: Text(review.comment),
                    trailing: Wrap(
                      spacing: 6,
                      children: <Widget>[
                        IconButton(
                          tooltip: 'Approve',
                          onPressed: () =>
                              community.moderateReview(review, true),
                          icon: const Icon(Icons.check),
                        ),
                        IconButton(
                          tooltip: 'Reject',
                          onPressed: () =>
                              community.moderateReview(review, false),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class InvoicePage extends StatelessWidget {
  const InvoicePage({super.key, required this.orderId, required this.totalPkr});

  final String orderId;
  final int totalPkr;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'STYLE SATHI',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            Text('Invoice for $orderId'),
            const Divider(height: 28),
            Row(
              children: <Widget>[
                const Expanded(child: Text('Order Total')),
                Text(formatPkr(totalPkr)),
              ],
            ),
            const Spacer(),
            const Text(
              'This local invoice contains no external tax or payment data.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
