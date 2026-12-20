import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/colors.dart';
import '../../../data/providers.dart';
import '../application/crop_math.dart';
import 'crop_viewer.dart';
import '../../../core/errors/user_message.dart';
import '../../../shared/icons/komi_icon.dart';

/// Seleção de uma região da página para recortar (RF-029). A página
/// original não é alterada.
class CropScreen extends ConsumerStatefulWidget {
  const CropScreen({
    super.key,
    required this.comicId,
    required this.page,
    required this.imagePath,
  });
  final int comicId;
  final int page;
  final String imagePath;

  @override
  ConsumerState<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends ConsumerState<CropScreen> {
  CropRect _crop = CropRect.initial;
  CropHandle? _handle;
  Size? _imageSize;
  bool _saving = false;
  late final ImageStream _stream;
  late final ImageStreamListener _listener;

  @override
  void initState() {
    super.initState();
    // Dimensões já com a orientação aplicada pelo decodificador.
    _stream = FileImage(File(widget.imagePath))
        .resolve(ImageConfiguration.empty);
    _listener = ImageStreamListener((info, _) {
      if (mounted) {
        setState(
          () => _imageSize = Size(
            info.image.width.toDouble(),
            info.image.height.toDouble(),
          ),
        );
      }
    });
    _stream.addListener(_listener);
  }

  @override
  void dispose() {
    _stream.removeListener(_listener);
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final path = await ref
          .read(cropServiceProvider)
          .create(
            sourcePath: widget.imagePath,
            comicId: widget.comicId,
            page: widget.page,
            left: _crop.left,
            top: _crop.top,
            right: _crop.right,
            bottom: _crop.bottom,
          );
      final id = await ref
          .read(cropRepositoryProvider)
          .add(widget.comicId, widget.page, path);
      if (!mounted) return;
      final crop =
          (await ref.read(cropRepositoryProvider).getForComic(widget.comicId))
              .firstWhere((c) => c.id == id);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => CropViewer(crop: crop, justCreated: true),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível recortar. ${userMessage(e)}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KomiColors.readerBackground,
      appBar: AppBar(
        backgroundColor: KomiColors.readerOverlay,
        foregroundColor: KomiColors.readerOnOverlay,
        title: Text('Recortar página ${widget.page + 1}'),
        actions: [
          TextButton(
            onPressed: () => setState(() => _crop = const CropRect(0, 0, 1, 1)),
            child: const Text('Página inteira'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _imageSize == null
                  ? const Center(child: CircularProgressIndicator())
                  : LayoutBuilder(
                      builder: (context, box) {
                        final imageRect = containRect(
                          _imageSize!,
                          box.biggest,
                        ).deflate(12);
                        return GestureDetector(
                          onPanStart: (d) => _handle = hitTestCrop(
                            _crop,
                            imageRect,
                            d.localPosition,
                          ),
                          onPanUpdate: (d) {
                            final h = _handle;
                            if (h == null) return;
                            setState(
                              () => _crop = dragCrop(
                                _crop,
                                h,
                                d.delta.dx / imageRect.width,
                                d.delta.dy / imageRect.height,
                              ),
                            );
                          },
                          onPanEnd: (_) => _handle = null,
                          child: Stack(
                            children: [
                              Positioned.fromRect(
                                rect: imageRect,
                                child: Image.file(
                                  File(widget.imagePath),
                                  fit: BoxFit.fill,
                                ),
                              ),
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _CropPainter(
                                    _crop.toRect(imageRect),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Arraste os cantos ou a seleção. O recorte é salvo à parte; a página não muda.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _saving || _imageSize == null ? null : _save,
                    icon: _saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const KomiIcon(Icons.crop),
                    label: const Text('Recortar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropPainter extends CustomPainter {
  _CropPainter(this.selection);
  final Rect selection;

  @override
  void paint(Canvas canvas, Size size) {
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(selection);
    canvas.drawPath(
      outside,
      Paint()..color = Colors.black.withValues(alpha: 0.6),
    );
    canvas.drawRect(
      selection,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white,
    );
    final handle = Paint()..color = Colors.white;
    for (final c in [
      selection.topLeft,
      selection.topRight,
      selection.bottomLeft,
      selection.bottomRight,
    ]) {
      canvas.drawCircle(c, 9, handle);
    }
  }

  @override
  bool shouldRepaint(_CropPainter old) => old.selection != selection;
}
