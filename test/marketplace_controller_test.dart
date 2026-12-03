import 'package:flutter_test/flutter_test.dart';

import 'package:customer_app/state/marketplace_controller.dart';

void main() {
  group('MarketplaceController', () {
    test('customer can submit a seller application', () {
      final controller = MarketplaceController();
      addTearDown(controller.dispose);

      controller.registerSeller(
        storeName: 'Tahir Store',
        businessId: 'BUS-001',
      );

      expect(controller.isSeller, isTrue);
      expect(controller.canSell, isFalse);
      expect(controller.sellerStatus, SellerStatus.pending);
      expect(controller.storeName, 'Tahir Store');
    });

    test('seller can create a listing for admin review', () {
      final controller = MarketplaceController();
      addTearDown(controller.dispose);
      controller.registerSeller(
        storeName: 'Tahir Store',
        businessId: 'BUS-001',
      );
      controller.setSellerStatus(SellerStatus.active);

      controller.addListing(name: 'Blue Loafers', pricePkr: 4000, stock: 5);

      expect(controller.listings, hasLength(1));
      expect(controller.listings.single.approved, isFalse);
      expect(controller.listings.single.active, isTrue);
    });

    test('admin can approve listings and suspend seller access', () {
      final controller = MarketplaceController();
      addTearDown(controller.dispose);
      controller.registerSeller(
        storeName: 'Tahir Store',
        businessId: 'BUS-001',
      );
      controller.setSellerStatus(SellerStatus.active);
      controller.addListing(name: 'Blue Loafers', pricePkr: 4000, stock: 5);
      final listing = controller.listings.single;

      controller.approveListing(listing, true);
      controller.setSellerStatus(SellerStatus.suspended);

      expect(listing.approved, isTrue);
      expect(controller.canSell, isFalse);
      expect(
        () => controller.addListing(
          name: 'Blocked Product',
          pricePkr: 1000,
          stock: 1,
        ),
        throwsStateError,
      );
    });
  });
}
