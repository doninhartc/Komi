/// Estado de um processo longo (escaneamento, backup, restauração).
enum ProcessStatus {
  running,
  completed,
  completedWithErrors,
  failed,
  cancelled,
}

/// Tipo de operação registrada no histórico de backup (seção 14.12).
enum BackupOperation { backup, restore }
