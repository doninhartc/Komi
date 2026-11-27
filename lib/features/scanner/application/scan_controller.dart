import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/library_folder.dart';
import '../../../domain/usecases/scan_library.dart';

sealed class ScanState {
  const ScanState();
}

final class ScanIdle extends ScanState {
  const ScanIdle();
}

final class ScanRunning extends ScanState {
  const ScanRunning(this.progress);
  final ScanProgress? progress;
}

final class ScanFinished extends ScanState {
  const ScanFinished(this.summary);
  final ScanSummary summary;
}

/// Executa o escaneamento somente quando solicitado (RN-002). Continua
/// rodando se o usuário sair da tela.
class ScanController extends Notifier<ScanState> {
  StreamSubscription<ScanEvent>? _sub;
  ScanCancellation? _cancel;

  @override
  ScanState build() {
    ref.onDispose(() => _sub?.cancel());
    return const ScanIdle();
  }

  bool get isRunning => state is ScanRunning;

  /// Escaneia [only] ou, se nulo, todas as pastas cadastradas.
  Future<void> start({List<LibraryFolder>? only}) async {
    if (isRunning) return;
    final targets =
        only ?? await ref.read(libraryFolderRepositoryProvider).getAll();
    if (targets.isEmpty) return;

    final cancel = _cancel = ScanCancellation();
    state = const ScanRunning(null);
    _sub = ref
        .read(scanLibraryProvider)(targets, cancellation: cancel)
        .listen(
          (event) => state = switch (event) {
            ScanProgress() => ScanRunning(event),
            ScanCompleted(:final summary) => ScanFinished(summary),
          },
          onError: (Object e) => state = ScanFinished(
            ScanSummary(
              foldersScanned: 0,
              found: 0,
              added: 0,
              alreadyInLibrary: 0,
              relinked: 0,
              becameUnavailable: 0,
              becameAvailable: 0,
              issues: const [],
              cancelled: true,
              duration: Duration.zero,
            ),
          ),
        );
  }

  void cancel() => _cancel?.cancel();

  /// Fecha o resumo e volta ao estado inicial.
  void dismiss() {
    if (!isRunning) state = const ScanIdle();
  }
}

final scanControllerProvider = NotifierProvider<ScanController, ScanState>(
  ScanController.new,
);
