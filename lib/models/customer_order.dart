import 'cart_item.dart';

enum OrderStatus {
  processing,
  packed,
  shipped,
  delivered,
  cancellationRequested,
  returnRequested,
  cancelled,
  refunded,
}

enum PaymentChoice { cashOnDelivery, demoCard }

class ShippingAddress {
  const ShippingAddress({
    required this.fullName,
    required this.phone,
    required this.addressLine,
    required this.city,
    required this.postalCode,
  });

  final String fullName;
  final String phone;
  final String addressLine;
  final String city;
  final String postalCode;

  String get formatted => '$addressLine, $city $postalCode';
}

class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.size,
    required this.colour,
    required this.quantity,
    required this.unitPricePkr,
  });

  factory OrderLine.fromCartItem(CartItem item) => OrderLine(
    productId: item.product.id,
    name: item.product.name,
    size: item.size.label,
    colour: item.colour.name,
    quantity: item.quantity,
    unitPricePkr: item.product.pricePkr,
  );

  final String productId;
  final String name;
  final String size;
  final String colour;
  final int quantity;
  final int unitPricePkr;

  int get lineTotalPkr => unitPricePkr * quantity;
}

class CustomerOrder {
  CustomerOrder({
    required this.id,
    required this.createdAt,
    required this.lines,
    required this.address,
    required this.payment,
    required this.shippingLabel,
    required this.shippingPkr,
    required this.subtotalPkr,
    required this.totalPkr,
    this.status = OrderStatus.processing,
  });

  final String id;
  final DateTime createdAt;
  final List<OrderLine> lines;
  final ShippingAddress address;
  final PaymentChoice payment;
  final String shippingLabel;
  final int shippingPkr;
  final int subtotalPkr;
  final int totalPkr;
  OrderStatus status;
}
