import 'dart:math';

final _rng = Random.secure();

/// UUID v4 em texto, para identificar registros entre aparelhos.
String newSyncId() {
  final b = List<int>.generate(16, (_) => _rng.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  String h(int i) => b[i].toRadixString(16).padLeft(2, '0');
  final x = List.generate(16, h);
  return '${x.sublist(0, 4).join()}-${x.sublist(4, 6).join()}-'
      '${x.sublist(6, 8).join()}-${x.sublist(8, 10).join()}-${x.sublist(10).join()}';
}
