import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:komi/core/vision/bubble_model_store.dart';

void main() {
  late HttpServer servidor;
  late Directory pasta;
  var pedidos = 0;
  var corpo = <int>[1, 2, 3, 4, 5];
  Duration? atraso;

  Future<File> destino() async => File('${pasta.path}/m.onnx');
  String hash(List<int> b) => sha256.convert(b).toString();
  String urlDe() => 'http://${servidor.address.host}:${servidor.port}/m';

  setUp(() async {
    pedidos = 0;
    atraso = null;
    corpo = [1, 2, 3, 4, 5];
    pasta = Directory.systemTemp.createTempSync();
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    servidor.listen((r) async {
      pedidos++;
      if (atraso != null) await Future<void>.delayed(atraso!);
      r.response.add(corpo);
      await r.response.close();
    });
  });
  tearDown(() => servidor.close(force: true));

  test(
    'baixa, confere o hash e depois usa o arquivo local sem baixar de novo',
    () async {
      final h = hash(corpo);
      final caminho = await baixarModelo(
        url: urlDe(),
        sha256Esperado: h,
        destino: destino,
      );
      expect(File(caminho).readAsBytesSync(), corpo);
      expect(await modeloLocal(sha256Esperado: h, destino: destino), caminho);
      await baixarModelo(url: urlDe(), sha256Esperado: h, destino: destino);
      expect(pedidos, 1);
    },
  );

  test('chamadas simultâneas compartilham um único download', () async {
    atraso = const Duration(milliseconds: 200);
    final h = hash(corpo);
    final r = await Future.wait([
      baixarModelo(url: urlDe(), sha256Esperado: h, destino: destino),
      baixarModelo(url: urlDe(), sha256Esperado: h, destino: destino),
    ]);
    expect(r[0], r[1]);
    expect(pedidos, 1);
  });

  test(
    'hash errado falha, apaga o parcial e uma nova tentativa funciona',
    () async {
      await expectLater(
        baixarModelo(url: urlDe(), sha256Esperado: 'errado', destino: destino),
        throwsA(isA<FileSystemException>()),
      );
      expect(File('${pasta.path}/m.onnx.parte').existsSync(), isFalse);
      expect(
        await modeloLocal(sha256Esperado: 'errado', destino: destino),
        isNull,
      );
      // A falha não ficou memorizada: agora com o hash certo baixa.
      final ok = await baixarModelo(
        url: urlDe(),
        sha256Esperado: hash(corpo),
        destino: destino,
      );
      expect(File(ok).existsSync(), isTrue);
      expect(pedidos, 2);
    },
  );

  test('servidor que não responde estoura o limite', () async {
    atraso = const Duration(seconds: 5);
    await expectLater(
      baixarModelo(
        url: urlDe(),
        sha256Esperado: hash(corpo),
        destino: destino,
        limite: const Duration(milliseconds: 300),
      ),
      throwsA(isA<TimeoutException>()),
    );
  });
}
