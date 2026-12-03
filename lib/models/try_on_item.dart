import 'package:flutter/material.dart';

enum TryOnCategory { outfit, glasses, watch, shoes }

class TryOnItem {
  const TryOnItem({
    required this.id,
    required this.label,
    required this.category,
    required this.icon,
    required this.defaultColor,
    required this.initialScale,
    required this.initialOffset,
  });

  final String id;
  final String label;
  final TryOnCategory category;
  final IconData icon;
  final Color defaultColor;
  final double initialScale;

  /// Normalized position relative to the center of the preview.
  final Offset initialOffset;
}

abstract final class TryOnItems {
  static const outfit = TryOnItem(
    id: 'outfit',
    label: 'Outfit',
    category: TryOnCategory.outfit,
    icon: Icons.checkroom,
    defaultColor: Color(0xFF247BB5),
    initialScale: 1,
    initialOffset: Offset(0, 0.05),
  );

  static const glasses = TryOnItem(
    id: 'glasses',
    label: 'Glasses',
    category: TryOnCategory.glasses,
    icon: Icons.visibility_outlined,
    defaultColor: Color(0xFF202020),
    initialScale: 0.55,
    initialOffset: Offset(0, -0.25),
  );

  static const watch = TryOnItem(
    id: 'watch',
    label: 'Watch',
    category: TryOnCategory.watch,
    icon: Icons.watch_outlined,
    defaultColor: Color(0xFFC9A227),
    initialScale: 0.5,
    initialOffset: Offset(0.27, 0.08),
  );

  static const shoes = TryOnItem(
    id: 'shoes',
    label: 'Shoes',
    category: TryOnCategory.shoes,
    icon: Icons.ice_skating_outlined,
    defaultColor: Color(0xFF5B6B7F),
    initialScale: 0.62,
    initialOffset: Offset(0, 0.36),
  );

  static const all = <TryOnItem>[outfit, glasses, watch, shoes];
}
