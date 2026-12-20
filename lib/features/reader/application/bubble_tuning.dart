/// Ajustes do Bubble Zoom, guardados nas preferências (valem para todas as
/// obras). O padrão é o mais simples: só saltar de balão em balão.
/// Maior aumento do balão que salta (4,0 = 400%). Ele sempre cabe na página:
/// se não houver espaço, cresce só até onde cabe (ver `balaoSaltando`).
const maxFatorSalto = 4.0;

class BubbleTuning {
  const BubbleTuning({
    this.sensibilidade = 0.5,
    this.margem = 0.9,
    this.avancoAutomatico = false,
    this.avancado = false,
    this.fatorSalto = 2.0,
  });

  /// 0–1: mais alta acha mais balões (aceita scores menores).
  final double sensibilidade;

  /// 0,7–1,0: folga ao redor do balão ampliado.
  final double margem;

  /// Passa sozinho ao próximo balão depois de um tempo (pausa por pressão).
  final bool avancoAutomatico;

  /// Recursos extras, sem tela nas configurações: pausa por ordem incerta com
  /// candidatos numerados, toque num balão para escolhê-lo e adicionar/remover
  /// balão por pressão longa.
  final bool avancado;

  /// Quanto cada balão cresce ao saltar da página (2,0 = o dobro).
  final double fatorSalto;

  /// Score mínimo do modelo: sensibilidade 0,5 = 0,5; 1 = 0,2; 0 = 0,8.
  double get limiarScore => 0.8 - 0.6 * sensibilidade;

  BubbleTuning copyWith({
    double? sensibilidade,
    double? margem,
    bool? avancoAutomatico,
    bool? avancado,
    double? fatorSalto,
  }) => BubbleTuning(
    sensibilidade: sensibilidade ?? this.sensibilidade,
    margem: margem ?? this.margem,
    avancoAutomatico: avancoAutomatico ?? this.avancoAutomatico,
    avancado: avancado ?? this.avancado,
    fatorSalto: fatorSalto ?? this.fatorSalto,
  );

  String encode() =>
      '$sensibilidade,$margem,${avancoAutomatico ? 1 : 0},${avancado ? 1 : 0},$fatorSalto';

  /// Tolera valores antigos (só 2 campos) e lixo.
  static BubbleTuning decode(String? s) {
    final p = s?.split(',');
    if (p == null || p.length < 2) return const BubbleTuning();
    return BubbleTuning(
      sensibilidade: (double.tryParse(p[0]) ?? 0.5).clamp(0.0, 1.0),
      margem: (double.tryParse(p[1]) ?? 0.9).clamp(0.7, 1.0),
      avancoAutomatico: p.length > 2 && p[2] == '1',
      avancado: p.length > 3 && p[3] == '1',
      fatorSalto: p.length > 4
          ? (double.tryParse(p[4]) ?? 1.3).clamp(1.1, maxFatorSalto)
          : 1.3,
    );
  }
}

const bubbleTuningPrefKey = 'bubble.tuning';
