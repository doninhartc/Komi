/// Metadados extraídos de `ComicInfo.xml` (RF-004).
class ComicMetadata {
  const ComicMetadata({
    this.title,
    this.series,
    this.number,
    this.volume,
    this.summary,
    this.writer,
    this.penciller,
    this.publisher,
    this.genre,
    this.pageCount,
  });

  final String? title;
  final String? series;
  final String? number;
  final int? volume;
  final String? summary;
  final String? writer;
  final String? penciller;
  final String? publisher;
  final String? genre;
  final int? pageCount;

  /// Número dentro da série como valor numérico (`"3"`, `"3.5"`), se possível.
  double? get numericNumber {
    final n = number?.trim().replaceAll(',', '.');
    if (n != null && n.isNotEmpty) return double.tryParse(n);
    return volume?.toDouble();
  }

  bool get isEmpty =>
      title == null &&
      series == null &&
      number == null &&
      summary == null &&
      writer == null &&
      penciller == null &&
      publisher == null &&
      genre == null;
}
