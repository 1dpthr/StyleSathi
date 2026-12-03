import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme/app_colors.dart';
import '../data/product_repository.dart';
import '../models/customer_order.dart';
import '../models/product.dart';
import '../state/account_scope.dart';
import '../widgets/product_placeholder_image.dart';

class ShippingAddressPage extends StatefulWidget {
  const ShippingAddressPage({super.key});

  @override
  State<ShippingAddressPage> createState() => _ShippingAddressPageState();
}

class _ShippingAddressPageState extends State<ShippingAddressPage> {
  final key = GlobalKey<FormState>();
  late final TextEditingController name;
  late final TextEditingController phone;
  late final TextEditingController address;
  late final TextEditingController city;
  late final TextEditingController postal;

  @override
  void initState() {
    super.initState();
    final saved = AccountScope.read(context).shippingAddress;
    name = TextEditingController(text: saved?.fullName);
    phone = TextEditingController(text: saved?.phone);
    address = TextEditingController(text: saved?.addressLine);
    city = TextEditingController(text: saved?.city);
    postal = TextEditingController(text: saved?.postalCode);
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    city.dispose();
    postal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shipping Address')),
      body: Form(
        key: key,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            _field(name, 'Full Name'),
            _field(phone, 'Phone Number', type: TextInputType.phone),
            _field(address, 'Street Address'),
            _field(city, 'City'),
            _field(postal, 'Postal Code', type: TextInputType.number),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                if (!key.currentState!.validate()) {
                  return;
                }
                AccountScope.read(context).saveShippingAddress(
                  ShippingAddress(
                    fullName: name.text.trim(),
                    phone: phone.text.trim(),
                    addressLine: address.text.trim(),
                    city: city.text.trim(),
                    postalCode: postal.text.trim(),
                  ),
                );
                Navigator.of(context).pop();
              },
              child: const Text('Save Address'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(hintText: label),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Required' : null,
      ),
    );
  }
}

class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final account = AccountScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Method')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          Text(
            'Select a Payment Method',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 14),
          _PaymentPreference(
            title: 'Cash on Delivery',
            subtitle: 'Pay when your order arrives',
            selected: account.preferredPayment == PaymentChoice.cashOnDelivery,
            onTap: () =>
                account.setPreferredPayment(PaymentChoice.cashOnDelivery),
          ),
          _PaymentPreference(
            title: 'Demo Card',
            subtitle: 'No real card is stored or charged',
            selected: account.preferredPayment == PaymentChoice.demoCard,
            onTap: () => account.setPreferredPayment(PaymentChoice.demoCard),
          ),
          const SizedBox(height: 18),
          Text(
            'A real payment method will replace the demo adapter when the '
            'company supplies its merchant provider.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _PaymentPreference extends StatelessWidget {
  const _PaymentPreference({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? AppColors.gold.withValues(alpha: 0.16) : null,
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}

class VirtualBodyProfilePage extends StatefulWidget {
  const VirtualBodyProfilePage({super.key, required this.onTryOn});

  final VoidCallback onTryOn;

  @override
  State<VirtualBodyProfilePage> createState() => _VirtualBodyProfilePageState();
}

class _VirtualBodyProfilePageState extends State<VirtualBodyProfilePage> {
  late double height;
  late String shape;

  @override
  void initState() {
    super.initState();
    final account = AccountScope.read(context);
    height = account.heightCm;
    shape = account.bodyShape;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage My Virtual Body')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          const SizedBox(
            height: 300,
            child: Icon(
              Icons.accessibility_new,
              size: 260,
              color: AppColors.inkMuted,
            ),
          ),
          Text(
            'Height: ${height.round()} cm',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: height,
            min: 120,
            max: 220,
            divisions: 100,
            onChanged: (value) => setState(() => height = value),
          ),
          DropdownButtonFormField<String>(
            initialValue: shape,
            decoration: const InputDecoration(labelText: 'Body profile'),
            items:
                const <String>['Balanced', 'Slim', 'Athletic', 'Curvy', 'Broad']
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
            onChanged: (value) => setState(() => shape = value ?? shape),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: () {
              AccountScope.read(context)
                  .updateVirtualBody(heightCm: height, bodyShape: shape);
              widget.onTryOn();
            },
            child: const Text('Save & Start Try-On'),
          ),
        ],
      ),
    );
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final unread = <bool>[true, true, false];

  @override
  Widget build(BuildContext context) {
    const messages = <String>[
      'Your wishlist item is still available.',
      'Try-on works best with a clear full-body photo.',
      'Welcome to Style Sathi.',
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: <Widget>[
          TextButton(
            onPressed: () => setState(() {
              for (var i = 0; i < unread.length; i++) {
                unread[i] = false;
              }
            }),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: messages.length,
        itemBuilder: (context, index) => ListTile(
          leading: Icon(
            unread[index]
                ? Icons.notifications_active
                : Icons.notifications_none,
            color: unread[index] ? AppColors.goldDark : AppColors.inkMuted,
          ),
          title: Text(messages[index]),
          subtitle: Text(index == 2 ? 'Earlier' : 'Today'),
          onTap: () => setState(() => unread[index] = false),
        ),
      ),
    );
  }
}

class WardrobeSuggestionsPage extends StatelessWidget {
  const WardrobeSuggestionsPage({
    super.key,
    required this.repository,
    required this.onOpenProduct,
  });

  final ProductRepository repository;
  final ValueChanged<Product> onOpenProduct;

  @override
  Widget build(BuildContext context) {
    final products = repository.all.take(6).toList(growable: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Wardrobe Suggestions')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onOpenProduct(product),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: ProductPlaceholderImage(
                      colors: product.placeholderColors,
                      icon: product.placeholderIcon,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(formatPkr(product.pricePkr)),
                      ],
                    ),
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
