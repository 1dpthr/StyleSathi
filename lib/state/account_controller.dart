import 'package:flutter/foundation.dart';

import '../models/customer_order.dart';
import '../models/customer_profile.dart';

/// Local account state with a backend-neutral interface.
///
/// Firebase will replace the storage implementation without requiring the
/// account screens to be rewritten.
class AccountController extends ChangeNotifier {
  AccountController({Set<String>? initialWishlist})
    : _profile = const CustomerProfile.demo(),
      _wishlistProductIds = initialWishlist ?? <String>{};

  CustomerProfile _profile;
  final Set<String> _wishlistProductIds;
  ShippingAddress? _shippingAddress;
  PaymentChoice _preferredPayment = PaymentChoice.cashOnDelivery;
  double _heightCm = 170;
  String _bodyShape = 'Balanced';

  CustomerProfile get profile => _profile;

  Set<String> get wishlistProductIds =>
      Set<String>.unmodifiable(_wishlistProductIds);

  int get wishlistCount => _wishlistProductIds.length;
  ShippingAddress? get shippingAddress => _shippingAddress;
  PaymentChoice get preferredPayment => _preferredPayment;
  double get heightCm => _heightCm;
  String get bodyShape => _bodyShape;

  bool isWishlisted(String productId) =>
      _wishlistProductIds.contains(productId);

  void updateProfile({
    required String username,
    required String email,
    required String phone,
  }) {
    final next = _profile.copyWith(
      displayName: username.trim(),
      username: username.trim(),
      email: email.trim(),
      phone: phone.trim(),
    );

    if (next.username == _profile.username &&
        next.email == _profile.email &&
        next.phone == _profile.phone) {
      return;
    }

    _profile = next;
    notifyListeners();
  }

  bool toggleWishlist(String productId) {
    final removed = _wishlistProductIds.remove(productId);
    if (!removed) {
      _wishlistProductIds.add(productId);
    }
    notifyListeners();
    return !removed;
  }

  bool removeFromWishlist(String productId) {
    final changed = _wishlistProductIds.remove(productId);
    if (changed) {
      notifyListeners();
    }
    return changed;
  }

  void saveShippingAddress(ShippingAddress address) {
    _shippingAddress = address;
    notifyListeners();
  }

  void setPreferredPayment(PaymentChoice choice) {
    if (_preferredPayment == choice) {
      return;
    }
    _preferredPayment = choice;
    notifyListeners();
  }

  void updateVirtualBody({
    required double heightCm,
    required String bodyShape,
  }) {
    _heightCm = heightCm.clamp(120, 220);
    _bodyShape = bodyShape;
    notifyListeners();
  }
}
