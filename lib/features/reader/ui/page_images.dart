import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../domain/reader/reader_models.dart';

/// Acesso às imagens das páginas de um documento.
class PageImages {
  PageImages(this.document);
  final ReaderDocument document;

  final _sizes = <int, Future<Size>>{};
  final _spreadSizes = <String, Future<List<Size>>>{};

  /// Proporção usada quando a página não pode ser lida.
  static const fallbackSize = Size(2, 3);

  /// Dimensões originais da página, lidas só do cabeçalho da imagem.
  Future<Size> sizeOf(int index) => _sizes.putIfAbsent(
    index,
    () => _readSize(document.pages[index]).catchError((_) => fallbackSize),
  );

  /// Dimensões das páginas de um spread (memorizado).
  Future<List<Size>> sizesOf(List<int> pages) => _spreadSizes.putIfAbsent(
    pages.join(','),
    () => Future.wait(pages.map(sizeOf)),
  );

  static Future<Size> _readSize(PageRef ref) async {
    switch (ref) {
      case FilePageRef(:final path):
        final buffer = await ui.ImmutableBuffer.fromFilePath(path);
        try {
          final descriptor = await ui.ImageDescriptor.encoded(buffer);
          final size = Size(
            descriptor.width.toDouble(),
            descriptor.height.toDouble(),
          );
          descriptor.dispose();
          return size;
        } finally {
          buffer.dispose();
        }
      case NetworkPageRef():
        throw UnimplementedError('Páginas online chegam na Fase 8');
    }
  }

  /// Imagem decodificada já reduzida a no máximo [maxWidth] pixels de
  /// largura, para limitar o uso de memória (RNF-001).
  ImageProvider provider(int index, {required int maxWidth}) {
    final ref = document.pages[index];
    final ImageProvider base = switch (ref) {
      FilePageRef(:final path) => FileImage(File(path)),
      NetworkPageRef() => throw UnimplementedError(
        'Páginas online chegam na Fase 8',
      ),
    };
    return ResizeImage(
      base,
      width: maxWidth,
      height: maxWidth * 6,
      policy: ResizeImagePolicy.fit,
    );
  }

  /// Caminho do arquivo da página, quando local (ex.: para usar como capa).
  String? filePath(int index) => switch (document.pages[index]) {
    FilePageRef(:final path) => path,
    NetworkPageRef() => null,
  };
}
