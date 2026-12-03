import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/try_on_item.dart';

/// Editing state for the privacy-first local try-on experience.
///
/// Position is normalized so a saved fit remains stable when the screen size
/// changes. A future pose-estimation engine can write the same transform values
/// without changing the editor.
class TryOnController extends ChangeNotifier {
  TryOnController({TryOnItem? initialItem})
    : _item = initialItem ?? TryOnItems.outfit {
    resetTransform(notify: false);
  }

  Uint8List? _personImage;
  bool _usesDemoModel = false;
  late TryOnItem _item;
  late Offset _offset;
  late double _scale;
  double _rotation = 0;
  double _opacity = 0.86;
  Color? _color;
  bool _showOverlay = true;
  int _savedLooks = 0;

  Uint8List? get personImage => _personImage;
  bool get usesDemoModel => _usesDemoModel;
  bool get hasPerson => _personImage != null || _usesDemoModel;
  TryOnItem get item => _item;
  Offset get offset => _offset;
  double get scale => _scale;
  double get rotation => _rotation;
  double get opacity => _opacity;
  Color get color => _color ?? _item.defaultColor;
  bool get showOverlay => _showOverlay;
  int get savedLooks => _savedLooks;

  void setPersonImage(Uint8List bytes) {
    _personImage = bytes;
    _usesDemoModel = false;
    resetTransform(notify: false);
    notifyListeners();
  }

  void useDemoModel() {
    _personImage = null;
    _usesDemoModel = true;
    resetTransform(notify: false);
    notifyListeners();
  }

  void clearPerson() {
    _personImage = null;
    _usesDemoModel = false;
    notifyListeners();
  }

  void selectItem(TryOnItem item) {
    if (_item.id == item.id) {
      return;
    }
    _item = item;
    _color = null;
    resetTransform(notify: false);
    notifyListeners();
  }

  void updateTransform({
    required Offset offset,
    required double scale,
    required double rotation,
  }) {
    _offset = Offset(
      offset.dx.clamp(-0.48, 0.48),
      offset.dy.clamp(-0.48, 0.48),
    );
    _scale = scale.clamp(0.2, 3);
    _rotation = rotation.clamp(-3.14, 3.14);
    notifyListeners();
  }

  void setOpacity(double value) {
    _opacity = value.clamp(0.3, 1);
    notifyListeners();
  }

  void setColor(Color color) {
    _color = color;
    notifyListeners();
  }

  void setShowOverlay(bool value) {
    if (_showOverlay == value) {
      return;
    }
    _showOverlay = value;
    notifyListeners();
  }

  void resetTransform({bool notify = true}) {
    _offset = _item.initialOffset;
    _scale = _item.initialScale;
    _rotation = 0;
    _opacity = 0.86;
    _showOverlay = true;
    if (notify) {
      notifyListeners();
    }
  }

  void saveLook() {
    _savedLooks++;
    notifyListeners();
  }
}
