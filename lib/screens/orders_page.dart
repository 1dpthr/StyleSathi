import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme/app_colors.dart';
import '../data/product_repository.dart';
import '../models/customer_order.dart';
import '../state/order_scope.dart';
import '../widgets/common.dart';
import '../widgets/product_placeholder_image.dart';
import 'community_pages.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key, required this.repository});

  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    final orders = OrderScope.of(context).orders;

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Orders')),
      body: SafeArea(
        top: false,
        child: orders.isEmpty
            ? const EmptyState(
                icon: Icons.shopping_bag_outlined,
                title: 'No orders yet',
                message: 'Completed checkouts will appear here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return _OrderCard(
                    order: order,
                    repository: repository,
                    onTrack: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OrderTrackingPage(order: order),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.repository,
    required this.onTrack,
  });

  final CustomerOrder order;
  final ProductRepository repository;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    final line = order.lines.first;
    final matching = repository.all.where((item) => item.id == line.productId);
    final product = matching.isEmpty ? repository.all.first : matching.first;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardGrey,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 92,
            height: 108,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: ProductPlaceholderImage(
                colors: product.placeholderColors,
                icon: product.placeholderIcon,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  line.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 5),
                Text('Size: ${line.size} • Qty: ${line.quantity}'),
                Text(order.id, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 5),
                Text(formatPkr(order.totalPkr)),
              ],
            ),
          ),
          SizedBox(
            width: 78,
            child: FilledButton(
              onPressed: onTrack,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(38),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: const Text('Track'),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderTrackingPage extends StatelessWidget {
  const OrderTrackingPage({super.key, required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final orders = OrderScope.of(context);
    final activeIndex = switch (order.status) {
      OrderStatus.processing || OrderStatus.cancellationRequested => 0,
      OrderStatus.packed => 1,
      OrderStatus.shipped => 2,
      OrderStatus.delivered ||
      OrderStatus.returnRequested ||
      OrderStatus.refunded => 3,
      OrderStatus.cancelled => 0,
    };
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Order Tracking')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
        children: <Widget>[
          Text(
            order.id,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 28),
          _TrackingTimeline(activeIndex: activeIndex),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardGrey,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Estimated Delivery: 5–7 working days'),
                const SizedBox(height: 8),
                Text('Deliver to: ${order.address.formatted}'),
                const SizedBox(height: 8),
                Text('Total: ${formatPkr(order.totalPkr)}'),
                const SizedBox(height: 8),
                Text('Status: ${order.status.name}'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    InvoicePage(orderId: order.id, totalPkr: order.totalPkr),
              ),
            ),
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('View Invoice'),
          ),
          const SizedBox(height: 12),
          if (order.status == OrderStatus.processing ||
              order.status == OrderStatus.packed)
            OutlinedButton(
              onPressed: () {
                orders.requestCancellation(order);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cancellation request submitted.'),
                  ),
                );
              },
              child: const Text('Request Cancellation'),
            ),
          if (order.status == OrderStatus.delivered)
            OutlinedButton(
              onPressed: () {
                orders.requestReturn(order);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Return request submitted.')),
                );
              },
              child: const Text('Request Return'),
            ),
          Text(
            'Tracking events are simulated until a shipping provider is connected.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _TrackingTimeline extends StatelessWidget {
  const _TrackingTimeline({required this.activeIndex});

  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    const labels = <String>['Confirmed', 'Preparing', 'Shipped', 'Delivered'];
    return Row(
      children: List<Widget>.generate(labels.length, (index) {
        final active = index <= activeIndex;
        return Expanded(
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  if (index > 0)
                    Expanded(
                      child: Divider(
                        color: active ? AppColors.gold : AppColors.divider,
                        thickness: 2,
                      ),
                    ),
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: active
                        ? AppColors.gold
                        : AppColors.divider,
                    child: active
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                  if (index < labels.length - 1)
                    Expanded(
                      child: Divider(
                        color: index < activeIndex
                            ? AppColors.gold
                            : AppColors.divider,
                        thickness: 2,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(labels[index], textAlign: TextAlign.center),
            ],
          ),
        );
      }),
    );
  }
}
