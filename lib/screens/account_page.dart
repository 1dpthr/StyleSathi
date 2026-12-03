import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import '../state/account_scope.dart';
import '../state/order_scope.dart';
import '../state/marketplace_scope.dart';
import 'account_details_page.dart';
import 'account_utilities_pages.dart';
import 'community_pages.dart';
import 'marketplace_roles_pages.dart';
import 'orders_page.dart';
import 'wishlist_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({
    super.key,
    required this.repository,
    required this.onOpenProduct,
    required this.onOpenTryOn,
    required this.onSignOut,
  });

  final ProductRepository repository;
  final ValueChanged<Product> onOpenProduct;
  final VoidCallback onOpenTryOn;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final account = AccountScope.of(context);
    final marketplace = MarketplaceScope.of(context);
    final orderCount = OrderScope.of(context).orders.length;
    final profile = account.profile;

    return SafeArea(
      bottom: false,
      child: ListView(
        key: const ValueKey<String>('account-scroll'),
        padding: const EdgeInsets.fromLTRB(15, 18, 15, 32),
        children: <Widget>[
          Text(
            'Account',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              const CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.cardGrey,
                child: Icon(Icons.person, color: AppColors.ink, size: 34),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Welcome Back, ${profile.displayName}!',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () => _push(
                    context,
                    VirtualBodyProfilePage(
                      onTryOn: () {
                        Navigator.of(context).pop();
                        onOpenTryOn();
                      },
                    ),
                  ),
                  icon: const Icon(Icons.accessibility_new_outlined),
                  label: const Text('Manage My Virtual Body'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton(
                  onPressed: null,
                  child: const Text('Try-On History'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('★  Loyalty Tier: Gold'),
          const SizedBox(height: 28),
          Text(
            'Shopping Activity',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 196,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _ActivityCard(
                    icon: Icons.shopping_bag_outlined,
                    label: 'My Orders',
                    caption:
                        '($orderCount ${orderCount == 1 ? 'Order' : 'Orders'})',
                    onTap: () =>
                        _push(context, OrdersPage(repository: repository)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ActivityCard(
                    icon: Icons.favorite_border,
                    label: 'WishList',
                    caption: '(${account.wishlistCount} Items)',
                    onTap: () => _push(
                      context,
                      WishlistPage(
                        repository: repository,
                        onOpenProduct: onOpenProduct,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _SettingsTile(
            icon: Icons.storefront_outlined,
            label: marketplace.isSeller
                ? 'Seller Dashboard'
                : 'Become a Seller',
            onTap: () => _push(context, const SellerPortalPage()),
          ),
          if (account.profile.email.trim().toLowerCase() ==
              kAdminEmail.toLowerCase()) ...<Widget>[
            const SizedBox(height: 12),
            _SettingsTile(
              icon: Icons.admin_panel_settings_outlined,
              label: 'Admin Console',
              onTap: () =>
                  _push(context, AdminConsolePage(repository: repository)),
            ),
          ],
          const SizedBox(height: 22),
          _SettingsTile(
            icon: Icons.auto_awesome_outlined,
            label: 'Wardrobe Suggestions',
            onTap: () => _push(
              context,
              WardrobeSuggestionsPage(
                repository: repository,
                onOpenProduct: onOpenProduct,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.history,
            label: 'Recently Viewed',
            onTap: () => _push(
              context,
              RecentlyViewedPage(
                repository: repository,
                onOpenProduct: onOpenProduct,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.support_agent,
            label: 'Help & Support',
            onTap: () => _push(context, const SupportChatPage()),
          ),
          const SizedBox(height: 12),
          Text(
            'Account Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardGrey,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: <Widget>[
                _SettingsTile(
                  icon: Icons.person_outline,
                  label: 'Account Details',
                  onTap: () => _push(context, const AccountDetailsPage()),
                ),
                _SettingsTile(
                  icon: Icons.credit_card_outlined,
                  label: 'Payment Method',
                  onTap: () => _push(context, const PaymentMethodsPage()),
                ),
                _SettingsTile(
                  icon: Icons.home_outlined,
                  label: 'Shipping Address',
                  onTap: () => _push(context, const ShippingAddressPage()),
                ),
                _SettingsTile(
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  onTap: () => _push(context, const NotificationsPage()),
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 168,
              child: FilledButton(
                onPressed: () => _confirmSignOut(context),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFEA4044),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Logout'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Your local cart will be cleared when you log out.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      onSignOut();
    }
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardGrey,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 58),
            const SizedBox(height: 12),
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(caption, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(bottom: BorderSide(color: AppColors.divider))
              : null,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 21),
            const SizedBox(width: 14),
            Expanded(child: Text(label)),
            const Icon(Icons.chevron_right, size: 20),
          ],
        ),
      ),
    );
  }
}
