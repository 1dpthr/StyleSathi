import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme/app_colors.dart';
import '../data/product_repository.dart';
import '../models/customer_order.dart';
import '../state/account_scope.dart';
import '../state/marketplace_controller.dart';
import '../state/marketplace_scope.dart';
import '../state/order_scope.dart';
import 'community_pages.dart';

const String kAdminEmail = String.fromEnvironment(
  'STYLE_SATHI_ADMIN_EMAIL',
  defaultValue: 'tahiramanat21@gmail.com',
);

class SellerPortalPage extends StatelessWidget {
  const SellerPortalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final marketplace = MarketplaceScope.of(context);
    return switch (marketplace.sellerStatus) {
      SellerStatus.notRegistered => const SellerRegistrationPage(),
      SellerStatus.pending => const _SellerStatusPage(
        title: 'Application Pending',
        message: 'Your seller application is waiting for administrator review.',
        icon: Icons.hourglass_top,
      ),
      SellerStatus.rejected => const _SellerStatusPage(
        title: 'Application Rejected',
        message:
            'Review your business information and contact support before '
            'applying again.',
        icon: Icons.cancel_outlined,
      ),
      _ => const SellerDashboardPage(),
    };
  }
}

class SellerRegistrationPage extends StatefulWidget {
  const SellerRegistrationPage({super.key});

  @override
  State<SellerRegistrationPage> createState() => _SellerRegistrationPageState();
}

class _SellerRegistrationPageState extends State<SellerRegistrationPage> {
  final key = GlobalKey<FormState>();
  final store = TextEditingController();
  final businessId = TextEditingController();

  @override
  void dispose() {
    store.dispose();
    businessId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Become a Seller')),
      body: Form(
        key: key,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            const Icon(Icons.storefront, size: 92, color: AppColors.gold),
            const SizedBox(height: 18),
            Text(
              'Open your Style Sathi store',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 28),
            TextFormField(
              key: const ValueKey<String>('seller-store-name'),
              controller: store,
              decoration: const InputDecoration(hintText: 'Store Name'),
              validator: _required,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey<String>('seller-business-id'),
              controller: businessId,
              decoration: const InputDecoration(hintText: 'CNIC / Business ID'),
              validator: _required,
            ),
            const SizedBox(height: 22),
            FilledButton(
              key: const ValueKey<String>('register-seller'),
              onPressed: () {
                if (!key.currentState!.validate()) {
                  return;
                }
                MarketplaceScope.read(context).registerSeller(
                  storeName: store.text,
                  businessId: businessId.text,
                );
              },
              child: const Text('Register as Seller'),
            ),
            const SizedBox(height: 12),
            Text(
              'An administrator must approve the application before products '
              'can be listed.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  static String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;
}

class _SellerStatusPage extends StatelessWidget {
  const _SellerStatusPage({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seller Application')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 86, color: AppColors.goldDark),
              const SizedBox(height: 18),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 10),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class SellerDashboardPage extends StatefulWidget {
  const SellerDashboardPage({super.key});

  @override
  State<SellerDashboardPage> createState() => _SellerDashboardPageState();
}

class _SellerDashboardPageState extends State<SellerDashboardPage> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final marketplace = MarketplaceScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          marketplace.storeName.isEmpty
              ? 'Seller Dashboard'
              : marketplace.storeName,
        ),
      ),
      body: IndexedStack(
        index: index,
        children: const <Widget>[
          _SellerOverview(),
          _SellerProducts(),
          _SellerOrders(),
          _SellerPayouts(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Products',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Payouts',
          ),
        ],
      ),
    );
  }
}

class _SellerOverview extends StatelessWidget {
  const _SellerOverview();

  @override
  Widget build(BuildContext context) {
    final marketplace = MarketplaceScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: <Widget>[
        Text(
          'Seller Store Dashboard',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _StatCard(
              label: 'Products',
              value: '${marketplace.listings.length}',
              icon: Icons.inventory_2_outlined,
            ),
            _StatCard(
              label: 'Orders',
              value: '${marketplace.sales.length}',
              icon: Icons.local_shipping_outlined,
            ),
            const _StatCard(
              label: 'Revenue',
              value: '4,250 pkr',
              icon: Icons.trending_up,
            ),
          ],
        ),
        if (marketplace.sellerStatus == SellerStatus.suspended) ...<Widget>[
          const SizedBox(height: 20),
          const Card(
            color: Color(0xFFFFCDD2),
            child: ListTile(
              leading: Icon(Icons.block),
              title: Text('Seller account suspended'),
              subtitle: Text('New listings are disabled until restored.'),
            ),
          ),
        ],
      ],
    );
  }
}

class _SellerProducts extends StatelessWidget {
  const _SellerProducts();

  Future<void> _setDiscount(BuildContext context, SellerListing listing) async {
    final selected = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Product discount'),
        children: <Widget>[
          for (final value in <int>[0, 10, 20, 30, 40, 50])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, value),
              child: Text(value == 0 ? 'No discount' : '$value% off'),
            ),
        ],
      ),
    );
    if (selected != null && context.mounted) {
      MarketplaceScope.read(context).setListingDiscount(listing, selected);
    }
  }

  Future<void> _addProduct(BuildContext context) async {
    final name = TextEditingController();
    final price = TextEditingController();
    final stock = TextEditingController();
    final sku = TextEditingController();
    final sizes = TextEditingController();
    final colours = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: name,
                decoration: const InputDecoration(hintText: 'Product Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Price PKR'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Stock'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sku,
                decoration: const InputDecoration(hintText: 'SKU'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sizes,
                decoration: const InputDecoration(
                  hintText: 'Sizes, comma separated',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: colours,
                decoration: const InputDecoration(
                  hintText: 'Colours, comma separated',
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true && name.text.trim().isNotEmpty && context.mounted) {
      MarketplaceScope.read(context).addListing(
        name: name.text.trim(),
        pricePkr: int.tryParse(price.text) ?? 0,
        stock: int.tryParse(stock.text) ?? 0,
        sku: sku.text.trim(),
        sizes: sizes.text
            .split(',')
            .map((value) => value.trim())
            .where((value) => value.isNotEmpty)
            .toList(),
        colours: colours.text
            .split(',')
            .map((value) => value.trim())
            .where((value) => value.isNotEmpty)
            .toList(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final marketplace = MarketplaceScope.of(context);
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: <Widget>[
          for (final listing in marketplace.listings)
            Card(
              child: ListTile(
                title: Text(listing.name),
                subtitle: Text(
                  '${formatPkr(listing.pricePkr)} • Stock ${listing.stock} • '
                  '${listing.approved ? 'Approved' : 'Pending review'}'
                  '${listing.discountPercent == 0 ? '' : ' • ${listing.discountPercent}% off'}',
                ),
                trailing: Wrap(
                  spacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    IconButton(
                      tooltip: 'Set discount',
                      onPressed: () => _setDiscount(context, listing),
                      icon: const Icon(Icons.percent),
                    ),
                    Switch(
                      value: listing.active,
                      onChanged: (value) =>
                          marketplace.updateListingStatus(listing, value),
                    ),
                  ],
                ),
              ),
            ),
          if (marketplace.listings.isEmpty)
            const Center(child: Text('No products listed yet.')),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey<String>('seller-add-product'),
        onPressed: marketplace.canSell ? () => _addProduct(context) : null,
        icon: const Icon(Icons.add),
        label: const Text('New Product'),
      ),
    );
  }
}

class _SellerOrders extends StatelessWidget {
  const _SellerOrders();

  @override
  Widget build(BuildContext context) {
    final marketplace = MarketplaceScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: <Widget>[
        for (final sale in marketplace.sales)
          Card(
            child: ListTile(
              title: Text(sale.id),
              subtitle: Text('${sale.customer} • ${formatPkr(sale.totalPkr)}'),
              trailing: DropdownButton<String>(
                value: sale.status,
                items:
                    const <String>[
                          'Processing',
                          'Packed',
                          'Shipped',
                          'Delivered',
                          'Cancelled',
                        ]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  if (value != null) {
                    marketplace.updateSaleStatus(sale, value);
                  }
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _SellerPayouts extends StatelessWidget {
  const _SellerPayouts();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: const <Widget>[
        _StatCard(
          label: 'Available Balance',
          value: '4,250 pkr',
          icon: Icons.account_balance_wallet_outlined,
        ),
        SizedBox(height: 18),
        Card(
          child: ListTile(
            title: Text('Payout method'),
            subtitle: Text('Will be connected with the payment provider'),
          ),
        ),
      ],
    );
  }
}

class AdminConsolePage extends StatelessWidget {
  const AdminConsolePage({super.key, required this.repository});

  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    final account = AccountScope.of(context);
    final authorized =
        account.profile.email.trim().toLowerCase() == kAdminEmail.toLowerCase();
    if (!authorized) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Console')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Text(
              'Access denied. Sign in with the configured administrator '
              'Firebase account.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return _AdminDashboard(repository: repository);
  }
}

class _AdminDashboard extends StatelessWidget {
  const _AdminDashboard({required this.repository});

  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    final marketplace = MarketplaceScope.of(context);
    final orderController = OrderScope.of(context);
    final orders = orderController.orders;
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: <Widget>[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              _StatCard(
                label: 'Seller',
                value: marketplace.isSeller ? '1' : '0',
                icon: Icons.store_outlined,
              ),
              _StatCard(
                label: 'Listings',
                value: '${marketplace.listings.length}',
                icon: Icons.fact_check_outlined,
              ),
              _StatCard(
                label: 'Customer Orders',
                value: '${orders.length}',
                icon: Icons.receipt_long_outlined,
              ),
              _StatCard(
                label: 'Catalogue',
                value: '${repository.all.length}',
                icon: Icons.inventory_2_outlined,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Seller Management',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.store),
              title: Text(
                marketplace.isSeller
                    ? marketplace.storeName
                    : 'No seller registered',
              ),
              subtitle: Text(marketplace.sellerStatus.name),
              trailing: marketplace.isSeller
                  ? marketplace.sellerStatus == SellerStatus.pending
                        ? Wrap(
                            spacing: 8,
                            children: <Widget>[
                              FilledButton(
                                onPressed: () => marketplace.setSellerStatus(
                                  SellerStatus.active,
                                ),
                                child: const Text('Approve'),
                              ),
                              OutlinedButton(
                                onPressed: () => marketplace.setSellerStatus(
                                  SellerStatus.rejected,
                                ),
                                child: const Text('Reject'),
                              ),
                            ],
                          )
                        : FilledButton(
                            onPressed: () => marketplace.setSellerStatus(
                              marketplace.sellerStatus == SellerStatus.suspended
                                  ? SellerStatus.active
                                  : SellerStatus.suspended,
                            ),
                            child: Text(
                              marketplace.sellerStatus == SellerStatus.suspended
                                  ? 'Restore'
                                  : 'Suspend',
                            ),
                          )
                  : null,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Cancellation & Return Requests',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final order in orders.where(
            (order) =>
                order.status == OrderStatus.cancellationRequested ||
                order.status == OrderStatus.returnRequested,
          ))
            Card(
              child: ListTile(
                title: Text(order.id),
                subtitle: Text(order.status.name),
                trailing: Wrap(
                  spacing: 8,
                  children: <Widget>[
                    FilledButton(
                      onPressed: () =>
                          orderController.resolveRequest(order, approve: true),
                      child: const Text('Approve'),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          orderController.resolveRequest(order, approve: false),
                      child: const Text('Reject'),
                    ),
                  ],
                ),
              ),
            ),
          if (!orders.any(
            (order) =>
                order.status == OrderStatus.cancellationRequested ||
                order.status == OrderStatus.returnRequested,
          ))
            const Text('No pending requests.'),
          const SizedBox(height: 18),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.rate_review_outlined),
            title: const Text('Review Moderation'),
            subtitle: const Text('Approve or reject customer reviews'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AdminReviewModerationPage(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Product Moderation',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final listing in marketplace.listings)
            Card(
              child: ListTile(
                title: Text(listing.name),
                subtitle: Text(
                  listing.approved ? 'Approved' : 'Pending review',
                ),
                trailing: FilledButton(
                  onPressed: () =>
                      marketplace.approveListing(listing, !listing.approved),
                  child: Text(listing.approved ? 'Revoke' : 'Approve'),
                ),
              ),
            ),
          const SizedBox(height: 18),
          Text('Audit Log', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (marketplace.auditLog.isEmpty)
            const Text('No administrative activity yet.'),
          for (final entry in marketplace.auditLog)
            ListTile(
              dense: true,
              leading: const Icon(Icons.history, size: 20),
              title: Text(entry),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        color: AppColors.cardGrey,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon),
              const SizedBox(height: 10),
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}
