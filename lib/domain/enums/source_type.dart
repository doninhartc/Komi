/// Origem de uma obra (seção 14.1).
enum SourceType {
  /// Pasta de imagens no armazenamento do dispositivo.
  localFolder,

  /// Arquivo CBZ local.
  localCbz,

  /// Arquivo CBR local.
  localCbr,

  /// Arquivo armazenado no Google Drive.
  drive;

  bool get isLocal => this != drive;
}
