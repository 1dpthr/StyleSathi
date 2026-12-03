import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/theme/app_colors.dart';
import '../models/product.dart';
import '../models/try_on_item.dart';
import '../state/try_on_controller.dart';

class TryOnPage extends StatefulWidget {
  const TryOnPage({super.key, this.product});

  final Product? product;

  @override
  State<TryOnPage> createState() => _TryOnPageState();
}

class _TryOnPageState extends State<TryOnPage> {
  final ImagePicker _picker = ImagePicker();
  late final TryOnController _controller = TryOnController(
    initialItem: _itemForProduct(widget.product),
  );
  bool _privacyAccepted = false;

  @override
  void didUpdateWidget(covariant TryOnPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product?.id != widget.product?.id) {
      _controller.selectItem(_itemForProduct(widget.product));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<bool> _ensurePrivacyConsent() async {
    if (_privacyAccepted) {
      return true;
    }
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Your photo stays private'),
        content: const Text(
          'This try-on editor processes the selected photo in memory. It does '
          'not upload or retain the photo unless a future save-to-cloud action '
          'clearly asks for permission.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Agree'),
          ),
        ],
      ),
    );
    _privacyAccepted = accepted ?? false;
    return _privacyAccepted;
  }

  Future<void> _pick(ImageSource source) async {
    if (!await _ensurePrivacyConsent()) {
      return;
    }
    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1600,
      );
      if (image == null) {
        return;
      }
      final bytes = await image.readAsBytes();
      if (bytes.isEmpty) {
        throw StateError('The selected image is empty.');
      }
      _controller.setPersonImage(bytes);
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'The photo could not be opened. Check camera/photo permission '
              'and try another image.',
            ),
          ),
        );
    }
  }

  void _saveLook() {
    _controller.saveLook();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Look saved in this session. Cloud saving will use Firebase '
            'Storage after its privacy rules are finalized.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (!_controller.hasPerson) {
            return _TryOnStart(
              product: widget.product,
              onCamera: () => _pick(ImageSource.camera),
              onGallery: () => _pick(ImageSource.gallery),
              onDemo: _controller.useDemoModel,
            );
          }
          return _TryOnEditor(
            controller: _controller,
            product: widget.product,
            onRetake: _controller.clearPerson,
            onSave: _saveLook,
          );
        },
      ),
    );
  }

  static TryOnItem _itemForProduct(Product? product) {
    final category = product?.category.toLowerCase() ?? '';
    if (category.contains('glass')) {
      return TryOnItems.glasses;
    }
    if (category.contains('watch')) {
      return TryOnItems.watch;
    }
    if (category.contains('shoe')) {
      return TryOnItems.shoes;
    }
    return TryOnItems.outfit;
  }
}

class _TryOnStart extends StatelessWidget {
  const _TryOnStart({
    required this.product,
    required this.onCamera,
    required this.onGallery,
    required this.onDemo,
  });

  final Product? product;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onDemo;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey<String>('try-on-start'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: <Widget>[
        Text(
          'Virtual Try On',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          product == null
              ? 'Choose a clear, well-lit full-body photo.'
              : 'Try ${product!.name} with a clear, well-lit photo.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 26),
        Container(
          height: 390,
          decoration: BoxDecoration(
            color: AppColors.cardGrey,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.divider),
          ),
          child: const Stack(
            alignment: Alignment.center,
            children: <Widget>[
              _BodyGuide(),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Text(
                  'Keep your face and full body inside the guide',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          key: const ValueKey<String>('try-on-camera'),
          onPressed: onCamera,
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('Take Photo'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const ValueKey<String>('try-on-gallery'),
          onPressed: onGallery,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Choose from Gallery'),
        ),
        const SizedBox(height: 12),
        TextButton(
          key: const ValueKey<String>('try-on-demo'),
          onPressed: onDemo,
          child: const Text('Use Demo Model'),
        ),
        const SizedBox(height: 12),
        Text(
          'Best results: stand straight, keep arms slightly away from your '
          'body, avoid loose backgrounds, and use even lighting.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _TryOnEditor extends StatefulWidget {
  const _TryOnEditor({
    required this.controller,
    required this.product,
    required this.onRetake,
    required this.onSave,
  });

  final TryOnController controller;
  final Product? product;
  final VoidCallback onRetake;
  final VoidCallback onSave;

  @override
  State<_TryOnEditor> createState() => _TryOnEditorState();
}

class _TryOnEditorState extends State<_TryOnEditor> {
  Offset _startOffset = Offset.zero;
  Offset _startFocalPoint = Offset.zero;
  double _startScale = 1;
  double _startRotation = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListView(
      key: const ValueKey<String>('try-on-editor'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            IconButton(
              tooltip: 'Choose a new photo',
              onPressed: widget.onRetake,
              icon: const Icon(Icons.arrow_back),
            ),
            Expanded(
              child: Text(
                'Virtual Try On',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              tooltip: 'Reset fit',
              onPressed: controller.resetTransform,
              icon: const Icon(Icons.restart_alt),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 0.72,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    _PersonCanvas(controller: controller),
                    if (controller.showOverlay)
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onScaleStart: (details) {
                          _startOffset = controller.offset;
                          _startFocalPoint = details.localFocalPoint;
                          _startScale = controller.scale;
                          _startRotation = controller.rotation;
                        },
                        onScaleUpdate: (details) {
                          controller.updateTransform(
                            offset:
                                _startOffset +
                                Offset(
                                  (details.localFocalPoint.dx -
                                          _startFocalPoint.dx) /
                                      size.width,
                                  (details.localFocalPoint.dy -
                                          _startFocalPoint.dy) /
                                      size.height,
                                ),
                            scale: _startScale * details.scale,
                            rotation: _startRotation + details.rotation,
                          );
                        },
                        child: _TryOnOverlay(
                          controller: controller,
                          canvasSize: size,
                        ),
                      ),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          child: Text(
                            controller.showOverlay ? 'AFTER' : 'BEFORE',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    controller.setShowOverlay(!controller.showOverlay),
                child: Text(
                  controller.showOverlay ? 'Show Before' : 'Show After',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey<String>('save-look'),
                onPressed: widget.onSave,
                icon: const Icon(Icons.bookmark_outline),
                label: const Text('Save Look'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text('Try an item', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final item in TryOnItems.all)
              ChoiceChip(
                avatar: Icon(item.icon, size: 18),
                label: Text(item.label),
                selected: controller.item.id == item.id,
                onSelected: (_) => controller.selectItem(item),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text('Colour', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          children:
              <Color>[
                    controller.item.defaultColor,
                    AppColors.gold,
                    const Color(0xFF1D4F91),
                    const Color(0xFF9C2842),
                    const Color(0xFF202020),
                  ]
                  .map(
                    (color) => InkWell(
                      onTap: () => controller.setColor(color),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: controller.color == color
                                ? Colors.white
                                : AppColors.divider,
                            width: 3,
                          ),
                          boxShadow: controller.color == color
                              ? const <BoxShadow>[
                                  BoxShadow(
                                    color: AppColors.goldDark,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                  )
                  .toList(),
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            const Text('Opacity'),
            Expanded(
              child: Slider(
                value: controller.opacity,
                min: 0.3,
                max: 1,
                onChanged: controller.setOpacity,
              ),
            ),
          ],
        ),
        Text(
          'Drag to position. Pinch to resize and rotate. Manual adjustment is '
          'available so unusual poses, body shapes, and camera angles do not '
          'block the experience.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _PersonCanvas extends StatelessWidget {
  const _PersonCanvas({required this.controller});

  final TryOnController controller;

  @override
  Widget build(BuildContext context) {
    final bytes = controller.personImage;
    if (bytes != null) {
      return ColoredBox(
        color: AppColors.cardGrey,
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const _DemoPerson(),
        ),
      );
    }
    return const _DemoPerson();
  }
}

class _DemoPerson extends StatelessWidget {
  const _DemoPerson();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFE8E5DF),
      child: Center(
        child: Icon(
          Icons.accessibility_new,
          size: 270,
          color: Color(0xFFB8B3AA),
        ),
      ),
    );
  }
}

class _TryOnOverlay extends StatelessWidget {
  const _TryOnOverlay({required this.controller, required this.canvasSize});

  final TryOnController controller;
  final Size canvasSize;

  @override
  Widget build(BuildContext context) {
    final baseSize = switch (controller.item.category) {
      TryOnCategory.outfit => 210.0,
      TryOnCategory.glasses => 125.0,
      TryOnCategory.watch => 92.0,
      TryOnCategory.shoes => 145.0,
    };
    final translation = Offset(
      controller.offset.dx * canvasSize.width,
      controller.offset.dy * canvasSize.height,
    );

    return Center(
      child: Transform.translate(
        offset: translation,
        child: Transform.rotate(
          angle: controller.rotation,
          child: Transform.scale(
            scale: controller.scale,
            child: Icon(
              controller.item.icon,
              size: baseSize,
              color: controller.color.withValues(alpha: controller.opacity),
              shadows: const <Shadow>[
                Shadow(
                  color: Colors.black38,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BodyGuide extends StatelessWidget {
  const _BodyGuide();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(220, 330),
      painter: _BodyGuidePainter(),
    );
  }
}

class _BodyGuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final center = Offset(size.width / 2, size.height * 0.17);
    canvas.drawCircle(center, size.width * 0.12, paint);
    final path = Path()
      ..moveTo(size.width * 0.38, size.height * 0.3)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.48,
        size.width * 0.29,
        size.height * 0.72,
      )
      ..lineTo(size.width * 0.18, size.height * 0.96)
      ..moveTo(size.width * 0.62, size.height * 0.3)
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.48,
        size.width * 0.71,
        size.height * 0.72,
      )
      ..lineTo(size.width * 0.82, size.height * 0.96)
      ..moveTo(size.width * 0.38, size.height * 0.3)
      ..lineTo(size.width * 0.62, size.height * 0.3)
      ..moveTo(size.width * 0.29, size.height * 0.72)
      ..lineTo(size.width * 0.71, size.height * 0.72);
    canvas.drawPath(path, paint);

    final dashPaint = Paint()
      ..color = AppColors.inkMuted
      ..strokeWidth = 1;
    for (var y = 15.0; y < size.height; y += 16) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, math.min(y + 8, size.height)),
        dashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
