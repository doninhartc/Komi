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

/// O escaneamento parou por um erro inesperado (fora do tratamento por
/// arquivo/pasta). Obras já cadastradas até ali permanecem na biblioteca.
final class ScanFailed extends ScanState {
  const ScanFailed(this.message);
  final String message;
}

/// Executa o escaneamento somente quando solicitado (RN-002). Continua
/// rodando se o usuário sair da tela.
class ScanController extends Notifier<ScanState> {
  StreamSubscription<ScanEvent>? _sub;
  ScanCancellation? _cancel;

  @override
  ScanState build() {
    ref.onDispose(() {
      _sub?.cancel();
      _autoClose?.cancel();
    });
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
            ScanCompleted(:final summary) => _finished(summary),
          },
          onError: (Object e) => state = ScanFailed(e.toString()),
        );
  }

  Timer? _autoClose;

  /// Resumo sem problemas some sozinho depois de alguns segundos.
  ScanState _finished(ScanSummary summary) {
    _autoClose?.cancel();
    final done = ScanFinished(summary);
    if (summary.issues.isEmpty) {
      _autoClose = Timer(const Duration(seconds: 6), () {
        if (identical(state, done)) dismiss();
      });
    }
    return done;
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
