import 'package:flutter/material.dart';

import '../data/product_repository.dart';
import '../models/product.dart';
import '../screens/account_page.dart';
import '../screens/cart_page.dart';
import '../screens/checkout_flow_page.dart';
import '../screens/home_page.dart';
import '../screens/product_details_page.dart';
import '../screens/search_page.dart';
import '../screens/try_on_page.dart';
import '../state/search_controller.dart';
import '../state/cart_scope.dart';
import '../state/community_scope.dart';
import '../widgets/app_bottom_nav_bar.dart';

/// Root shell holding the five bottom navigation destinations.
///
/// Product Details is pushed on top of this shell with [Navigator.push], so
/// returning from it restores the previously selected tab.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.repository,
    required this.onSignOut,
  });

  final ProductRepository repository;
  final VoidCallback onSignOut;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final ProductSearchController _searchController = ProductSearchController();
  AppDestination _current = AppDestination.home;
  Product? _tryOnProduct;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectDestination(AppDestination destination) {
    if (_current == destination) {
      return;
    }
    setState(() => _current = destination);
  }

  void _openProduct(Product product) {
    CommunityScope.read(context).recordProductView(product.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsPage(
          product: product,
          onTryOn: () => _openTryOn(product, closeDetails: true),
        ),
      ),
    );
  }

  void _openTryOn(Product? product, {bool closeDetails = false}) {
    if (closeDetails) {
      Navigator.of(context).pop();
    }
    setState(() {
      _tryOnProduct = product;
      _current = AppDestination.camera;
    });
  }

  void _openCheckout() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckoutFlowPage(cart: CartScope.read(context)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps each tab's scroll position and text input alive
      // while switching, matching the behaviour of the reference designs.
      body: IndexedStack(
        index: _current.index,
        children: <Widget>[
          HomePage(
            repository: widget.repository,
            onOpenSearch: () => _selectDestination(AppDestination.search),
            onOpenAccount: () => _selectDestination(AppDestination.person),
            onOpenProduct: _openProduct,
            onTryNow: () => _openTryOn(null),
          ),
          SearchPage(
            repository: widget.repository,
            controller: _searchController,
            onOpenProduct: _openProduct,
          ),
          TryOnPage(product: _tryOnProduct),
          CartPage(
            onBrowse: () => _selectDestination(AppDestination.search),
            onCheckout: _openCheckout,
          ),
          AccountPage(
            repository: widget.repository,
            onOpenProduct: _openProduct,
            onOpenTryOn: () => _openTryOn(null),
            onSignOut: widget.onSignOut,
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        current: _current,
        onSelect: _selectDestination,
      ),
    );
  }
}
