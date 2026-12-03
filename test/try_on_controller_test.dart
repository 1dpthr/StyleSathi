import 'package:flutter_test/flutter_test.dart';

import 'package:customer_app/models/try_on_item.dart';
import 'package:customer_app/state/try_on_controller.dart';

void main() {
  group('TryOnController', () {
    test('starts with a stable category preset', () {
      final controller = TryOnController(initialItem: TryOnItems.glasses);
      addTearDown(controller.dispose);

      expect(controller.item, TryOnItems.glasses);
      expect(controller.offset, TryOnItems.glasses.initialOffset);
      expect(controller.scale, TryOnItems.glasses.initialScale);
      expect(controller.hasPerson, isFalse);
    });

    test('demo model activates the editor without storing a photo', () {
      final controller = TryOnController();
      addTearDown(controller.dispose);

      controller.useDemoModel();

      expect(controller.hasPerson, isTrue);
      expect(controller.usesDemoModel, isTrue);
      expect(controller.personImage, isNull);
    });

    test('transform input is clamped to safe editable bounds', () {
      final controller = TryOnController();
      addTearDown(controller.dispose);

      controller.updateTransform(
        offset: const Offset(2, -2),
        scale: 10,
        rotation: 8,
      );

      expect(controller.offset, const Offset(0.48, -0.48));
      expect(controller.scale, 3);
      expect(controller.rotation, 3.14);
    });

    test('switching item restores its calibrated preset', () {
      final controller = TryOnController();
      addTearDown(controller.dispose);
      controller.updateTransform(
        offset: const Offset(0.2, 0.2),
        scale: 2,
        rotation: 1,
      );

      controller.selectItem(TryOnItems.shoes);

      expect(controller.item, TryOnItems.shoes);
      expect(controller.offset, TryOnItems.shoes.initialOffset);
      expect(controller.scale, TryOnItems.shoes.initialScale);
      expect(controller.rotation, 0);
    });

    test('before and after comparison preserves the fit', () {
      final controller = TryOnController();
      addTearDown(controller.dispose);
      controller.updateTransform(
        offset: const Offset(0.1, 0.15),
        scale: 1.2,
        rotation: 0.3,
      );

      controller.setShowOverlay(false);
      controller.setShowOverlay(true);

      expect(controller.offset, const Offset(0.1, 0.15));
      expect(controller.scale, 1.2);
      expect(controller.rotation, 0.3);
      expect(controller.showOverlay, isTrue);
    });

    test('saved look count is session-scoped', () {
      final controller = TryOnController();
      addTearDown(controller.dispose);

      controller.saveLook();
      controller.saveLook();

      expect(controller.savedLooks, 2);
    });
  });
}
