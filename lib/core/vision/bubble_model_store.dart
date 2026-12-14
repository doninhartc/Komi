import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

/// Modelo de detecção de balões (D-BZ-1). Não fica no repositório: é baixado
/// na primeira vez e conferido por SHA-256 antes de ser usado.
///
/// Fonte: ogkalu/comic-text-and-bubble-detector, licença Apache-2.0 (declarada
/// nos metadados do model card). Versão int8, 43,8 MB.
const bubbleModelUrl =
    'https://huggingface.co/ogkalu/comic-text-and-bubble-detector/resolve/main/detector_int8.onnx';
const bubbleModelSha256 =
    'b5022ad46416b6fe4f88b0cc082cfd2ff5b1cfc624088c2f19879485493f5913';
const _nomeArquivo = 'detector_int8.onnx';

/// Progresso do download em andamento (0 a 1; `null` quando não há download
/// ou o tamanho é desconhecido).
final progressoModelo = ValueNotifier<double?>(null);

String? _verificado; // caminho já conferido por hash nesta execução
Future<String>? _baixando; // um único download por vez

/// `true` se a conexão atual é de dados móveis (o app avisa antes de baixar).
Future<bool> emDadosMoveis() async {
  try {
    final r = await Connectivity().checkConnectivity();
    return r.contains(ConnectivityResult.mobile) &&
        !r.contains(ConnectivityResult.wifi) &&
        !r.contains(ConnectivityResult.ethernet);
  } catch (_) {
    return false;
  }
}

Future<File> _destinoPadrao() async =>
    File('${(await getApplicationSupportDirectory()).path}/$_nomeArquivo');

/// Caminho do modelo se ele já está no aparelho e confere com o hash; senão
/// `null`. Não baixa nada.
Future<String?> modeloLocal({
  String sha256Esperado = bubbleModelSha256,
  Future<File> Function()? destino,
}) async {
  final f = await (destino ?? _destinoPadrao)();
  if (_verificado == f.path && await f.exists()) return f.path;
  if (await f.exists() && await _hashDe(f) == sha256Esperado) {
    return _verificado = f.path;
  }
  return null;
}

/// Baixa o modelo, conferindo o SHA-256 antes de usar. Chamadas simultâneas
/// compartilham o mesmo download; falhas não ficam memorizadas (a próxima
/// chamada tenta de novo). Nunca executa nada baixado.
///
/// [limite] vale para a conexão e para cada pausa sem receber dados.
Future<String> baixarModelo({
  String url = bubbleModelUrl,
  String sha256Esperado = bubbleModelSha256,
  Future<File> Function()? destino,
  Duration limite = const Duration(seconds: 30),
}) {
  return _baixando ??=
      _baixar(
        url,
        sha256Esperado,
        destino ?? _destinoPadrao,
        limite,
      ).whenComplete(() {
        _baixando = null;
        progressoModelo.value = null;
      });
}

Future<String> _baixar(
  String url,
  String sha256Esperado,
  Future<File> Function() destino,
  Duration limite,
) async {
  final pronto = await modeloLocal(
    sha256Esperado: sha256Esperado,
    destino: destino,
  );
  if (pronto != null) return pronto;
  final alvo = await destino();
  final temporario = File('${alvo.path}.parte');
  final cliente = HttpClient()..connectionTimeout = limite;
  try {
    final resposta =
        await (await cliente.getUrl(Uri.parse(url)).timeout(limite))
            .close()
            .timeout(limite);
    if (resposta.statusCode != 200) {
      throw HttpException('download do modelo falhou: ${resposta.statusCode}');
    }
    final total = resposta.contentLength > 0 ? resposta.contentLength : null;
    var recebido = 0;
    progressoModelo.value = total == null ? null : 0;
    final sink = temporario.openWrite();
    try {
      await for (final bloco in resposta.timeout(limite)) {
        sink.add(bloco);
        recebido += bloco.length;
        if (total != null) progressoModelo.value = recebido / total;
      }
    } finally {
      await sink.close();
    }
  } catch (_) {
    if (await temporario.exists()) await temporario.delete();
    rethrow;
  } finally {
    cliente.close(force: true);
  }

  if (await _hashDe(temporario) != sha256Esperado) {
    await temporario.delete();
    throw const FileSystemException('hash do modelo não confere');
  }
  if (await alvo.exists()) await alvo.delete();
  await temporario.rename(alvo.path);
  return _verificado = alvo.path;
}

Future<String> _hashDe(File arquivo) async {
  final digest = await sha256.bind(arquivo.openRead()).first;
  return digest.toString();
}
