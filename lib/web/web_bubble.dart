import 'dart:typed_data';
import 'dart:ui';

import 'package:image/image.dart' as img;

import '../core/vision/bubble_detector.dart';
import '../core/vision/bubble_model_store.dart' show bubbleModelUrl;
import '../features/reader/application/balloon_navigation.dart';

/// Balões de uma página, já na ordem de leitura, e o tamanho da imagem.
class PageBubbles {
  const PageBubbles(this.size, this.boxes);
  final Size size;
  final List<Rect> boxes;
}

/// Bubble Zoom no navegador: o mesmo detector do app (ONNX), rodando no
/// computador do usuário. O modelo (44 MB) é baixado do Hugging Face pelo
/// navegador, que o guarda em cache; nenhuma página sai do computador.
///
/// shortcut: sem conferir o SHA-256 do modelo (o app confere), e a decodificação
/// da página roda na thread principal; mover para um worker se travar a tela.
class WebBubbles {
  WebBubbles({BubbleDetector? detector})
    : _detector = detector ?? BubbleDetector(caminhoModelo: bubbleModelUrl);
  final BubbleDetector _detector;
  final _cache = <String, PageBubbles>{};

  Future<PageBubbles> of(
    String key,
    Uint8List bytes, {
    required bool rtl,
  }) async {
    final k = '$key:$rtl';
    final hit = _cache[k];
    if (hit != null) return hit;
    final page = img.decodeImage(bytes);
    if (page == null) throw const FormatException('Imagem ilegível');
    final found = await _detector.detectar(page);
    final boxes = ordenarLeitura([
      for (final b in found)
        Rect.fromLTRB(
          b.x0.toDouble(),
          b.y0.toDouble(),
          b.x1.toDouble(),
          b.y1.toDouble(),
        ),
    ], rtl: rtl);
    return _cache[k] = PageBubbles(
      Size(page.width.toDouble(), page.height.toDouble()),
      boxes,
    );
  }
}

/// Matriz que enquadra [box] (em pixels da imagem) numa tela [view], com a
/// imagem desenhada em "contain". [margem] 1.4 deixa 40% de respiro.
({double zoom, Offset center}) enquadrar(
  Rect box,
  Size image,
  Size view, {
  double margem = 1.4,
}) {
  final s = (view.width / image.width) < (view.height / image.height)
      ? view.width / image.width
      : view.height / image.height;
  final off = Offset(
    (view.width - image.width * s) / 2,
    (view.height - image.height * s) / 2,
  );
  final onScreen = Rect.fromLTRB(
    box.left * s + off.dx,
    box.top * s + off.dy,
    box.right * s + off.dx,
    box.bottom * s + off.dy,
  );
  final zw = view.width / (onScreen.width * margem);
  final zh = view.height / (onScreen.height * margem);
  final z = (zw < zh ? zw : zh).clamp(1.0, 4.0);
  return (zoom: z, center: onScreen.center);
}
