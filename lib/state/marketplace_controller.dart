import 'package:flutter/foundation.dart';

enum SellerStatus { notRegistered, pending, active, suspended, rejected }

class SellerListing {
  SellerListing({
    required this.name,
    required this.pricePkr,
    required this.stock,
    this.approved = false,
    this.active = true,
    this.sku = '',
    this.sizes = const <String>[],
    this.colours = const <String>[],
    this.discountPercent = 0,
  });

  String name;
  int pricePkr;
  int stock;
  bool approved;
  bool active;
  String sku;
  List<String> sizes;
  List<String> colours;
  int discountPercent;
}

class SellerSale {
  SellerSale({
    required this.id,
    required this.customer,
    required this.totalPkr,
    this.status = 'Processing',
  });

  final String id;
  final String customer;
  final int totalPkr;
  String status;
}

/// Local role and seller operations state.
///
/// The public interface is intentionally backend-neutral. Firestore and custom
/// claims can replace its storage and authorization checks later.
class MarketplaceController extends ChangeNotifier {
  SellerStatus _sellerStatus = SellerStatus.notRegistered;
  String _storeName = '';
  String _businessId = '';

  final List<SellerListing> _listings = <SellerListing>[];
  final List<SellerSale> _sales = <SellerSale>[
    SellerSale(id: 'SS-675642', customer: 'Demo Customer', totalPkr: 4250),
  ];
  final List<String> _auditLog = <String>[];

  SellerStatus get sellerStatus => _sellerStatus;
  bool get isSeller => _sellerStatus != SellerStatus.notRegistered;
  bool get canSell => _sellerStatus == SellerStatus.active;
  String get storeName => _storeName;
  String get businessId => _businessId;
  List<SellerListing> get listings =>
      List<SellerListing>.unmodifiable(_listings);
  List<SellerSale> get sales => List<SellerSale>.unmodifiable(_sales);
  List<String> get auditLog => List<String>.unmodifiable(_auditLog);

  void registerSeller({required String storeName, required String businessId}) {
    _storeName = storeName.trim();
    _businessId = businessId.trim();
    _sellerStatus = SellerStatus.pending;
    _auditLog.insert(0, 'Seller application submitted: $_storeName');
    notifyListeners();
  }

  void setSellerStatus(SellerStatus status) {
    if (!isSeller || _sellerStatus == status) {
      return;
    }
    _sellerStatus = status;
    _auditLog.insert(0, 'Seller status changed to ${status.name}');
    notifyListeners();
  }

  void addListing({
    required String name,
    required int pricePkr,
    required int stock,
    String sku = '',
    List<String> sizes = const <String>[],
    List<String> colours = const <String>[],
  }) {
    if (!canSell) {
      throw StateError('Seller account is not active.');
    }
    _listings.add(
      SellerListing(
        name: name,
        pricePkr: pricePkr,
        stock: stock,
        sku: sku,
        sizes: sizes,
        colours: colours,
      ),
    );
    _auditLog.insert(0, 'Product submitted for review: $name');
    notifyListeners();
  }

  void updateListingStatus(SellerListing listing, bool active) {
    listing.active = active;
    _auditLog.insert(0, '${listing.name} active status set to $active');
    notifyListeners();
  }

  void approveListing(SellerListing listing, bool approved) {
    listing.approved = approved;
    _auditLog.insert(
      0,
      '${listing.name} ${approved ? 'approved' : 'approval revoked'}',
    );
    notifyListeners();
  }

  void updateSaleStatus(SellerSale sale, String status) {
    sale.status = status;
    _auditLog.insert(0, '${sale.id} status changed to $status');
    notifyListeners();
  }

  void setListingDiscount(SellerListing listing, int percent) {
    listing.discountPercent = percent.clamp(0, 90);
    _auditLog.insert(
      0,
      '${listing.name} discount set to ${listing.discountPercent}%',
    );
    notifyListeners();
  }
}
