import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme/app_colors.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import '../state/account_scope.dart';
import '../state/cart_scope.dart';
import '../widgets/common.dart';
import '../widgets/product_placeholder_image.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({
    super.key,
    required this.repository,
    required this.onOpenProduct,
  });

  final ProductRepository repository;
  final ValueChanged<Product> onOpenProduct;

  @override
  Widget build(BuildContext context) {
    final account = AccountScope.of(context);
    final products = repository.all
        .where((product) => account.isWishlisted(product.id))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('WishList')),
      body: SafeArea(
        top: false,
        child: products.isEmpty
            ? const EmptyState(
                icon: Icons.favorite_border,
                title: 'Your wishlist is empty',
                message: 'Save products to find them quickly later.',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                children: <Widget>[
                  Text(
                    '(${products.length} Items)',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 42),
                  Center(
                    child: SizedBox(
                      width: 164,
                      child: FilledButton(
                        onPressed: () => _addAll(context, products),
                        child: const Text('Add all to Cart'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Shopping Activity',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  for (final product in products) ...<Widget>[
                    _WishlistItem(
                      product: product,
                      onOpen: () => onOpenProduct(product),
                      onRemove: () => account.removeFromWishlist(product.id),
                      onAdd: () => _addOne(context, product),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
      ),
    );
  }

  void _addAll(BuildContext context, List<Product> products) {
    var added = 0;
    for (final product in products) {
      added += _addProductToCart(context, product);
    }
    _showResult(context, added);
  }

  void _addOne(BuildContext context, Product product) {
    _showResult(context, _addProductToCart(context, product));
  }

  int _addProductToCart(BuildContext context, Product product) {
    final sizes = product.sizes.where((size) => size.isInStock);
    if (sizes.isEmpty || product.colours.isEmpty) {
      return 0;
    }
    return CartScope.read(context).addItem(
      product: product,
      size: sizes.first,
      colour: product.colours.first,
    );
  }

  void _showResult(BuildContext context, int added) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added == 0
                ? 'Items are already at their stock limit'
                : '$added item${added == 1 ? '' : 's'} added to your cart',
          ),
        ),
      );
  }
}

class _WishlistItem extends StatelessWidget {
  const _WishlistItem({
    required this.product,
    required this.onOpen,
    required this.onRemove,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onOpen;
  final VoidCallback onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final size =
        product.sizes.where((option) => option.isInStock).firstOrNull?.label ??
        product.sizes.first.label;

    return Material(
      color: AppColors.cardGrey,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 92,
                height: 110,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: ProductPlaceholderImage(
                    colors: product.placeholderColors,
                    icon: product.placeholderIcon,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Size: $size',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatPkr(product.pricePkr),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextButton(
                            onPressed: onRemove,
                            child: const Text('Remove'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: FilledButton(
                            onPressed: onAdd,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(38),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            child: const Text('Add Cart'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
