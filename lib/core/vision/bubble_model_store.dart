import 'dart:io';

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

/// Garante que o modelo esteja no armazenamento do app e devolve o caminho.
///
/// Baixa só se o arquivo local não existir ou não bater com o hash. Nunca
/// executa nada baixado: o arquivo é só carregado pelo ONNX Runtime.
Future<String> garantirModeloBaixado({
  String url = bubbleModelUrl,
  String sha256Esperado = bubbleModelSha256,
}) async {
  final pasta = await getApplicationSupportDirectory();
  final destino = File('${pasta.path}/$_nomeArquivo');
  if (await destino.exists() && await _hashDe(destino) == sha256Esperado) {
    return destino.path;
  }

  final temporario = File('${destino.path}.parte');
  final cliente = HttpClient();
  try {
    final resposta = await (await cliente.getUrl(Uri.parse(url))).close();
    if (resposta.statusCode != 200) {
      throw HttpException('download do modelo falhou: ${resposta.statusCode}');
    }
    final sink = temporario.openWrite();
    await resposta.pipe(sink);
  } finally {
    cliente.close();
  }

  if (await _hashDe(temporario) != sha256Esperado) {
    await temporario.delete();
    throw const FileSystemException('hash do modelo não confere');
  }
  if (await destino.exists()) await destino.delete();
  await temporario.rename(destino.path);
  return destino.path;
}

Future<String> _hashDe(File arquivo) async {
  final digest = await sha256.bind(arquivo.openRead()).first;
  return digest.toString();
}
