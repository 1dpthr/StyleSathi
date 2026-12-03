import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/customer_order.dart';

class OrderController extends ChangeNotifier {
  final List<CustomerOrder> _orders = <CustomerOrder>[];
  int _sequence = 675642;

  List<CustomerOrder> get orders => List<CustomerOrder>.unmodifiable(_orders);

  CustomerOrder placeOrder({
    required List<CartItem> cartItems,
    required ShippingAddress address,
    required PaymentChoice payment,
    required String shippingLabel,
    required int shippingPkr,
  }) {
    if (cartItems.isEmpty) {
      throw StateError('Cannot place an empty order.');
    }
    final lines = cartItems.map(OrderLine.fromCartItem).toList(growable: false);
    final subtotal = lines.fold<int>(0, (sum, line) => sum + line.lineTotalPkr);
    final order = CustomerOrder(
      id: 'SS-${_sequence++}',
      createdAt: DateTime.now(),
      lines: lines,
      address: address,
      payment: payment,
      shippingLabel: shippingLabel,
      shippingPkr: shippingPkr,
      subtotalPkr: subtotal,
      totalPkr: subtotal + shippingPkr,
    );
    _orders.insert(0, order);
    notifyListeners();
    return order;
  }

  bool requestCancellation(CustomerOrder order) {
    if (order.status != OrderStatus.processing &&
        order.status != OrderStatus.packed) {
      return false;
    }
    order.status = OrderStatus.cancellationRequested;
    notifyListeners();
    return true;
  }

  bool requestReturn(CustomerOrder order) {
    if (order.status != OrderStatus.delivered) {
      return false;
    }
    order.status = OrderStatus.returnRequested;
    notifyListeners();
    return true;
  }

  void resolveRequest(CustomerOrder order, {required bool approve}) {
    if (order.status == OrderStatus.cancellationRequested) {
      order.status = approve ? OrderStatus.cancelled : OrderStatus.processing;
    } else if (order.status == OrderStatus.returnRequested) {
      order.status = approve ? OrderStatus.refunded : OrderStatus.delivered;
    }
    notifyListeners();
  }
}
