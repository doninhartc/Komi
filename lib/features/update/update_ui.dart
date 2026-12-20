import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../data/providers.dart';
import '../../data/update/update_service.dart';
import '../../shared/icons/komi_icon.dart';

final updateCheckerProvider = Provider<UpdateChecker>(
  (ref) => UpdateChecker(http.Client()),
);

final installedVersionProvider = FutureProvider<({String version, int build})>((
  ref,
) async {
  final p = await PackageInfo.fromPlatform();
  return (version: p.version, build: int.tryParse(p.buildNumber) ?? 0);
});

/// Verificação automática (no máximo a cada 6 horas e sem barulho: se falhar,
/// só não mostra nada). Atualização disponível aparece no Início e em Ajustes.
final availableUpdateProvider = FutureProvider<AppRelease?>((ref) async {
  final prefs = ref.read(preferencesRepositoryProvider);
  final last = int.tryParse(await prefs.get('update.lastCheck') ?? '') ?? 0;
  final agora = DateTime.now().millisecondsSinceEpoch;
  if (agora - last < const Duration(hours: 6).inMilliseconds) return null;
  try {
    final v = await ref.read(installedVersionProvider.future);
    final r = await ref
        .read(updateCheckerProvider)
        .check(installed: v.version, installedBuild: v.build);
    await prefs.set('update.lastCheck', '$agora');
    return r;
  } catch (_) {
    return null;
  }
});

/// Verificação pedida pela pessoa (Ajustes → Buscar atualização).
Future<AppRelease?> checkUpdateNow(WidgetRef ref) async {
  final v = await ref.read(installedVersionProvider.future);
  return ref
      .read(updateCheckerProvider)
      .check(installed: v.version, installedBuild: v.build);
}

String _tamanho(int? b) =>
    b == null ? '' : ' · ${(b / 1024 / 1024).toStringAsFixed(0)} MB';

/// Pergunta se quer instalar e acompanha o download até abrir o instalador.
Future<void> showUpdateDialog(BuildContext context, AppRelease r) async {
  final quer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Nova versão ${r.version}'),
      content: SingleChildScrollView(
        child: Text(
          '${r.notes.isEmpty ? 'Melhorias e correções.' : r.notes}\n\n'
          'O Komi baixa a atualização${_tamanho(r.sizeBytes)} e abre o instalador do Android. '
          'Se o Android pedir, permita que o Komi instale aplicativos. Sua biblioteca e seus dados ficam como estão.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Depois'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Instalar atualização'),
        ),
      ],
    ),
  );
  if (quer != true || !context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _Progresso(release: r),
  );
}

class _Progresso extends StatefulWidget {
  const _Progresso({required this.release});
  final AppRelease release;

  @override
  State<_Progresso> createState() => _ProgressoState();
}

class _ProgressoState extends State<_Progresso> {
  String _texto = 'Preparando…';
  int? _pct;
  bool _fim = false;

  @override
  void initState() {
    super.initState();
    OtaUpdate()
        .execute(
          widget.release.apkUrl,
          destinationFilename: 'Komi-${widget.release.version}.apk',
          sha256checksum: widget.release.sha256,
        )
        .listen(
          _evento,
          onError: (_) =>
              _erro('Não foi possível baixar a atualização. Tente de novo.'),
        );
  }

  void _erro(String msg) {
    if (mounted) {
      setState(() {
        _texto = msg;
        _fim = true;
        _pct = null;
      });
    }
  }

  void _evento(OtaEvent e) {
    if (!mounted) return;
    switch (e.status) {
      case OtaStatus.DOWNLOADING:
        setState(() {
          _pct = int.tryParse(e.value ?? '');
          _texto = 'Baixando a atualização… ${_pct ?? 0}%';
        });
      case OtaStatus.INSTALLING:
        setState(() {
          _texto = 'Abrindo o instalador do Android…';
          _pct = 100;
          _fim = true;
        });
      case OtaStatus.CHECKSUM_ERROR:
        _erro(
          'O arquivo baixado não confere (checksum). Por segurança, não instalei.',
        );
      case OtaStatus.PERMISSION_NOT_GRANTED_ERROR:
        _erro(
          'O Android não deixou o Komi instalar. Ative "Instalar apps desconhecidos" para o Komi e tente de novo.',
        );
      case OtaStatus.DOWNLOAD_ERROR ||
          OtaStatus.INTERNAL_ERROR ||
          OtaStatus.ALREADY_RUNNING_ERROR ||
          OtaStatus.INSTALLATION_ERROR:
        _erro('Não foi possível concluir a atualização. Tente de novo.');
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Atualizando o Komi'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(value: _pct == null ? null : _pct! / 100),
        const SizedBox(height: 12),
        Text(_texto),
      ],
    ),
    actions: [
      if (_fim)
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
    ],
  );
}

/// Aviso no Início quando há versão nova.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(availableUpdateProvider).value;
    if (r == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      color: scheme.tertiaryContainer,
      child: ListTile(
        leading: KomiIcon(Icons.download, color: scheme.onTertiaryContainer),
        title: Text(
          'Nova versão ${r.version} disponível',
          style: TextStyle(color: scheme.onTertiaryContainer),
        ),
        trailing: TextButton(
          onPressed: () => showUpdateDialog(context, r),
          child: const Text('Atualizar'),
        ),
      ),
    );
  }
}
