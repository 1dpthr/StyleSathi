import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme/app_colors.dart';
import '../models/customer_order.dart';
import '../state/account_scope.dart';
import '../state/cart_controller.dart';
import '../state/order_scope.dart';

class CheckoutFlowPage extends StatefulWidget {
  const CheckoutFlowPage({super.key, required this.cart});

  final CartController cart;

  @override
  State<CheckoutFlowPage> createState() => _CheckoutFlowPageState();
}

class _CheckoutFlowPageState extends State<CheckoutFlowPage> {
  final _addressKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _postalCode = TextEditingController();

  int _step = 0;
  bool _expressShipping = false;
  PaymentChoice _payment = PaymentChoice.cashOnDelivery;
  bool _processing = false;
  CustomerOrder? _order;

  int get _shippingPkr => _expressShipping ? 500 : 250;
  int get _totalPkr => widget.cart.subtotalPkr + _shippingPkr;

  @override
  void initState() {
    super.initState();
    final account = AccountScope.read(context);
    final saved = account.shippingAddress;
    if (saved != null) {
      _name.text = saved.fullName;
      _phone.text = saved.phone;
      _address.text = saved.addressLine;
      _city.text = saved.city;
      _postalCode.text = saved.postalCode;
    }
    _payment = account.preferredPayment;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _city.dispose();
    _postalCode.dispose();
    super.dispose();
  }

  void _continueFromAddress() {
    if (_addressKey.currentState!.validate()) {
      setState(() => _step = 1);
    }
  }

  Future<void> _placeOrder() async {
    if (_processing || widget.cart.isEmpty) {
      return;
    }
    setState(() => _processing = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) {
      return;
    }
    final order = OrderScope.read(context).placeOrder(
      cartItems: widget.cart.items,
      address: ShippingAddress(
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        addressLine: _address.text.trim(),
        city: _city.text.trim(),
        postalCode: _postalCode.text.trim(),
      ),
      payment: _payment,
      shippingLabel: _expressShipping
          ? 'Express shipping (3–5 days)'
          : 'Standard shipping (5–7 days)',
      shippingPkr: _shippingPkr,
    );
    widget.cart.clear();
    setState(() {
      _order = order;
      _processing = false;
      _step = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _step == 3
            ? null
            : BackButton(
                onPressed: _step == 0 ? null : () => setState(() => _step--),
              ),
        automaticallyImplyLeading: _step != 3,
        title: Text(switch (_step) {
          0 => 'Shipping Information',
          1 => 'Payment Method',
          2 => 'Review Order',
          _ => 'Order Confirmed',
        }),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            if (_step < 3) _ProgressHeader(step: _step),
            Expanded(
              child: switch (_step) {
                0 => _shippingStep(),
                1 => _paymentStep(),
                2 => _reviewStep(),
                _ => _confirmationStep(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _shippingStep() {
    return Form(
      key: _addressKey,
      child: ListView(
        key: const ValueKey<String>('shipping-step'),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
        children: <Widget>[
          _field(_name, 'Full Name', TextInputType.name, 'shipping-name'),
          _field(_phone, 'Phone Number', TextInputType.phone, 'shipping-phone'),
          _field(
            _address,
            'Street Address',
            TextInputType.streetAddress,
            'shipping-address',
          ),
          _field(_city, 'City', TextInputType.text, 'shipping-city'),
          _field(
            _postalCode,
            'Postal Code',
            TextInputType.number,
            'shipping-postal-code',
          ),
          const SizedBox(height: 12),
          Text(
            'Shipping Method',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          _ShippingOption(
            selected: !_expressShipping,
            onTap: () => setState(() => _expressShipping = false),
            title: const Text('Standard shipping (5–7 days)'),
            subtitle: const Text('250 pkr'),
          ),
          _ShippingOption(
            selected: _expressShipping,
            onTap: () => setState(() => _expressShipping = true),
            title: const Text('Express shipping (3–5 days)'),
            subtitle: const Text('500 pkr'),
          ),
          const SizedBox(height: 18),
          FilledButton(
            key: const ValueKey<String>('continue-to-payment'),
            onPressed: _continueFromAddress,
            child: const Text('Continue to Payment'),
          ),
        ],
      ),
    );
  }

  Widget _paymentStep() {
    return ListView(
      key: const ValueKey<String>('payment-step'),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
      children: <Widget>[
        Text(
          'Select a Payment Method',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 14),
        _PaymentCard(
          title: 'Cash on Delivery (COD)',
          subtitle: 'Pay when your order arrives',
          icon: Icons.payments_outlined,
          selected: _payment == PaymentChoice.cashOnDelivery,
          onTap: () => setState(() => _payment = PaymentChoice.cashOnDelivery),
        ),
        const SizedBox(height: 12),
        _PaymentCard(
          title: 'Demo Card',
          subtitle: 'Simulated approval — no card or charge',
          icon: Icons.credit_card,
          selected: _payment == PaymentChoice.demoCard,
          onTap: () => setState(() => _payment = PaymentChoice.demoCard),
        ),
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardGrey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: <Widget>[
              const Expanded(child: Text('Overall Total')),
              Text(
                formatPkr(_totalPkr),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        FilledButton(
          key: const ValueKey<String>('review-order'),
          onPressed: () => setState(() => _step = 2),
          child: const Text('Review Order'),
        ),
      ],
    );
  }

  Widget _reviewStep() {
    return ListView(
      key: const ValueKey<String>('review-step'),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
      children: <Widget>[
        _ReviewPanel(
          title: 'Order Summary',
          children: <Widget>[
            for (final item in widget.cart.items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.product.name),
                subtitle: Text(
                  'Size ${item.size.label} • ${item.colour.name} • Qty ${item.quantity}',
                ),
                trailing: Text(formatPkr(item.lineTotalPkr)),
              ),
          ],
        ),
        _ReviewPanel(
          title: 'Shipping Details',
          children: <Widget>[
            Text(_name.text.trim()),
            Text(
              '${_address.text.trim()}, ${_city.text.trim()} ${_postalCode.text.trim()}',
            ),
            Text(_phone.text.trim()),
          ],
        ),
        _ReviewPanel(
          title: 'Payment Method',
          children: <Widget>[
            Text(
              _payment == PaymentChoice.cashOnDelivery
                  ? 'Cash on Delivery'
                  : 'Demo Card — simulated approval',
            ),
          ],
        ),
        _ReviewPanel(
          title: 'Total',
          children: <Widget>[
            _amountRow('Subtotal', widget.cart.subtotalPkr),
            _amountRow('Shipping', _shippingPkr),
            const Divider(),
            _amountRow('Order Total', _totalPkr, bold: true),
          ],
        ),
        FilledButton(
          key: const ValueKey<String>('place-order'),
          onPressed: _processing ? null : _placeOrder,
          child: _processing
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Place Order'),
        ),
      ],
    );
  }

  Widget _confirmationStep() {
    final order = _order!;
    return ListView(
      key: const ValueKey<String>('confirmation-step'),
      padding: const EdgeInsets.fromLTRB(28, 42, 28, 30),
      children: <Widget>[
        const CircleAvatar(
          radius: 74,
          backgroundColor: AppColors.gold,
          child: Icon(Icons.check, color: Colors.white, size: 92),
        ),
        const SizedBox(height: 26),
        Text(
          'Order Confirmed',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text(
          'Your order ${order.id} has been placed successfully.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 34),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.receipt_long_outlined),
          label: const Text('View Your Orders'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
          child: const Text('Continue Shopping'),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    TextInputType keyboard,
    String fieldKey,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        key: ValueKey<String>(fieldKey),
        controller: controller,
        keyboardType: keyboard,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(hintText: label),
        validator: (value) =>
            value == null || value.trim().isEmpty ? '$label is required' : null,
      ),
    );
  }

  Widget _amountRow(String label, int value, {bool bold = false}) {
    final style = bold ? Theme.of(context).textTheme.titleMedium : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: style)),
          Text(formatPkr(value), style: style),
        ],
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    const labels = <String>['Shipping', 'Payment', 'Review'];
    return Container(
      color: const Color(0xFF3D3B3A),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: List<Widget>.generate(labels.length, (index) {
          final active = index <= step;
          return Expanded(
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 11,
                  backgroundColor: active ? AppColors.gold : Colors.white30,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(fontSize: 11, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    labels[index],
                    style: TextStyle(
                      color: active ? Colors.white : Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.gold.withValues(alpha: 0.16)
          : AppColors.cardGrey,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? AppColors.goldDark : AppColors.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShippingOption extends StatelessWidget {
  const _ShippingOption({
    required this.selected,
    required this.onTap,
    required this.title,
    required this.subtitle,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget title;
  final Widget subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? AppColors.goldDark : AppColors.inkMuted,
      ),
      title: title,
      subtitle: subtitle,
    );
  }
}

class _ReviewPanel extends StatelessWidget {
  const _ReviewPanel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}
