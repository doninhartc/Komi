/// Origem de uma obra (seção 14.1).
enum SourceType {
  /// Pasta de imagens no armazenamento do dispositivo.
  localFolder,

  /// Arquivo CBZ local.
  localCbz,

  /// Arquivo CBR local.
  localCbr,

  /// Arquivo armazenado no Google Drive.
  drive,

  /// Atalho para uma página de site: só título, sinopse e capa ficam no
  /// aparelho; a leitura abre na WebView integrada.
  web;

  bool get isLocal => this != drive && this != web;
}
