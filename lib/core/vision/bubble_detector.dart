import 'dart:typed_data';

import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:image/image.dart' as img;

import 'bubble_postprocess.dart';
import 'classic_bubble_detector.dart';

/// Entrada do modelo treinado a 640 px (README do modelo).
const detectorTamanho = 640;

/// Detector de balões com ONNX Runtime, rodando só no aparelho (D-ON-12).
///
/// Modelo: ogkalu/comic-text-and-bubble-detector (RT-DETR, Apache-2.0),
/// versão int8. Entrada `images` [1, 3, 640, 640] em 0–1; entrada
/// `orig_target_sizes` [1, 2] em (largura, altura).
class BubbleDetector {
  BubbleDetector({required this.caminhoModelo});

  /// Caminho do arquivo .onnx no armazenamento do app (ver bubble_model_store.dart).
  final String caminhoModelo;
  OrtSession? _sessao;

  Future<OrtSession> _carregar() async {
    return _sessao ??= await OnnxRuntime().createSession(caminhoModelo);
  }

  /// Detecta balões numa página já decodificada. Caixas em pixels da página.
  Future<List<BubbleBox>> detectar(img.Image pagina) async => [
    for (final d in filtrarBaloes(
      await detectarPreparado(
        prepararEntrada(pagina),
        pagina.width,
        pagina.height,
      ),
    ))
      BubbleBox(d.x0.round(), d.y0.round(), d.x1.round(), d.y1.round()),
  ];

  /// Saída do modelo sem filtrar (todas as classes e scores), com o tensor já
  /// pronto (permite preparar a imagem fora da thread da interface).
  /// [largura] e [altura] são os da página original. Quem chama aplica
  /// [filtrarBaloes] com o limiar desejado, sem rodar o modelo de novo.
  Future<List<RawDetection>> detectarPreparado(
    Float32List preparada,
    int largura,
    int altura,
  ) async {
    final sessao = await _carregar();
    final entrada = await OrtValue.fromList(preparada, [
      1,
      3,
      detectorTamanho,
      detectorTamanho,
    ]);
    final tamanhos = await OrtValue.fromList(
      Int64List.fromList([largura, altura]),
      [1, 2],
    );
    final saidas = await sessao.run({
      'images': entrada,
      'orig_target_sizes': tamanhos,
    });
    try {
      final rotulos = await saidas['labels']!.asFlattenedList();
      final caixas = await saidas['boxes']!.asFlattenedList();
      final scores = await saidas['scores']!.asFlattenedList();
      return decodificarSaida(rotulos, caixas, scores);
    } finally {
      for (final v in saidas.values) {
        await v.dispose();
      }
      await entrada.dispose();
      await tamanhos.dispose();
    }
  }

  Future<void> fechar() async {
    await _sessao?.close();
    _sessao = null;
  }
}

/// Converte a página para o tensor NCHW float32 em 0–1 (canais R, G, B).
Float32List prepararEntrada(img.Image pagina) {
  // Tons de cinza (1 canal) ou paleta chegariam com G e B zerados.
  final rgb = pagina.numChannels == 3 && pagina.format == img.Format.uint8
      ? pagina
      : pagina.convert(format: img.Format.uint8, numChannels: 3);
  final redim = img.copyResize(
    rgb,
    width: detectorTamanho,
    height: detectorTamanho,
    interpolation: img.Interpolation.linear,
  );
  const n = detectorTamanho * detectorTamanho;
  final dados = Float32List(3 * n);
  var k = 0;
  for (var y = 0; y < detectorTamanho; y++) {
    for (var x = 0; x < detectorTamanho; x++) {
      final p = redim.getPixel(x, y);
      dados[k] = p.r / 255.0;
      dados[n + k] = p.g / 255.0;
      dados[2 * n + k] = p.b / 255.0;
      k++;
    }
  }
  return dados;
}

/// Converte as saídas achatadas do modelo em detecções brutas.
/// `labels` e `scores` têm N valores; `boxes` tem N × 4 (x0, y0, x1, y1).
List<RawDetection> decodificarSaida(
  List<dynamic> labels,
  List<dynamic> boxes,
  List<dynamic> scores,
) {
  final n = scores.length;
  assert(
    labels.length == n && boxes.length == n * 4,
    'formato de saída inesperado',
  );
  return [
    for (var i = 0; i < n; i++)
      RawDetection(
        label: (labels[i] as num).toInt(),
        score: (scores[i] as num).toDouble(),
        x0: (boxes[4 * i] as num).toDouble(),
        y0: (boxes[4 * i + 1] as num).toDouble(),
        x1: (boxes[4 * i + 2] as num).toDouble(),
        y1: (boxes[4 * i + 3] as num).toDouble(),
      ),
  ];
}
