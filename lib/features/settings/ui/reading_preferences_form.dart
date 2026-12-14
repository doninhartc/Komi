import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/reader_settings.dart';
import '../../../domain/enums/enums.dart';
import '../../reader/application/reader_providers.dart';

/// Preferências de leitura (RF-039). Usado nos Ajustes e no leitor; as
/// alterações são salvas na hora e valem para LOCAL e ONLINE.
class ReadingPreferencesForm extends ConsumerWidget {
  const ReadingPreferencesForm({super.key, this.dense = false});

  /// Versão compacta para a folha dentro do leitor.
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readerSettingsProvider).value;
    if (settings == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    void save(ReaderSettings s) => ref.read(settingsRepositoryProvider).save(s);
    final text = Theme.of(context).textTheme;

    Widget section(String title, Widget child) => Padding(
      padding: EdgeInsets.fromLTRB(16, dense ? 8 : 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.titleSmall),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        section(
          'Direção de leitura',
          SegmentedButton<ReadingDirection>(
            segments: const [
              ButtonSegment(
                value: ReadingDirection.ltr,
                icon: Icon(Icons.arrow_forward),
                label: Text('Esq. → dir.'),
              ),
              ButtonSegment(
                value: ReadingDirection.rtl,
                icon: Icon(Icons.arrow_back),
                label: Text('Dir. → esq.'),
              ),
            ],
            selected: {settings.readingDirection},
            onSelectionChanged: (v) =>
                save(settings.copyWith(readingDirection: v.single)),
          ),
        ),
        section(
          'Páginas',
          SegmentedButton<PageMode>(
            segments: const [
              ButtonSegment(
                value: PageMode.single,
                icon: Icon(Icons.crop_portrait),
                label: Text('Única'),
              ),
              ButtonSegment(
                value: PageMode.double,
                icon: Icon(Icons.menu_book_outlined),
                label: Text('Dupla'),
              ),
            ],
            selected: {settings.pageMode},
            onSelectionChanged: (v) =>
                save(settings.copyWith(pageMode: v.single)),
          ),
        ),
        section(
          'Ajuste da imagem',
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final f in FitMode.values)
                ChoiceChip(
                  label: Text(f.label),
                  selected: settings.fitMode == f,
                  onSelected: (_) => save(settings.copyWith(fitMode: f)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: const Text('Teclas de volume'),
          subtitle: const Text(
            'Volume + avança, volume − volta (só no leitor)',
          ),
          value: settings.volumeKeysEnabled,
          onChanged: (v) => save(settings.copyWith(volumeKeysEnabled: v)),
        ),
        SwitchListTile(
          title: const Text('Bubble Zoom'),
          subtitle: const Text(
            'Amplia um balão por vez; toque nas bordas da tela para avançar. '
            'Na 1ª vez, pergunta se pode baixar o modelo (44 MB).',
          ),
          value: settings.bubbleZoomEnabled,
          onChanged: (v) => save(settings.copyWith(bubbleZoomEnabled: v)),
        ),
        if (settings.bubbleZoomEnabled) ...[
          section(
            'Bubble Zoom: modo',
            SegmentedButton<BubbleZoomMode>(
              segments: [
                for (final m in BubbleZoomMode.values)
                  ButtonSegment(value: m, label: Text(m.label)),
              ],
              selected: {settings.bubbleZoomMode},
              onSelectionChanged: (v) =>
                  save(settings.copyWith(bubbleZoomMode: v.single)),
            ),
          ),
          section(
            'Sensibilidade da detecção (menos balões ↔ mais balões)',
            _TuningSlider(
              inicial:
                  ref.watch(bubbleTuningProvider).value?.sensibilidade ?? 0.5,
              onEnd: (v) => _saveTuning(ref, sensibilidade: v),
            ),
          ),
          section(
            'Margem do zoom (mais perto ↔ mais folga)',
            _TuningSlider(
              inicial: ref.watch(bubbleTuningProvider).value?.margem ?? 0.9,
              min: 0.7,
              max: 1.0,
              onEnd: (v) => _saveTuning(ref, margem: v),
            ),
          ),
          section(
            'Bubble Zoom: velocidade (lenta a rápida)',
            Slider(
              value: settings.bubbleZoomSpeed,
              onChanged: (v) => save(settings.copyWith(bubbleZoomSpeed: v)),
            ),
          ),
        ],
      ],
    );
  }
}

void _saveTuning(WidgetRef ref, {double? sensibilidade, double? margem}) {
  final atual = ref.read(bubbleTuningProvider).value ?? const BubbleTuning();
  ref
      .read(preferencesRepositoryProvider)
      .set(
        bubbleTuningPrefKey,
        BubbleTuning(
          sensibilidade: sensibilidade ?? atual.sensibilidade,
          margem: margem ?? atual.margem,
        ).encode(),
      );
}

/// Barra que mostra o valor na hora e só grava ao soltar.
class _TuningSlider extends StatefulWidget {
  const _TuningSlider({
    required this.inicial,
    required this.onEnd,
    this.min = 0,
    this.max = 1,
  });
  final double inicial;
  final double min;
  final double max;
  final ValueChanged<double> onEnd;

  @override
  State<_TuningSlider> createState() => _TuningSliderState();
}

class _TuningSliderState extends State<_TuningSlider> {
  late double _v = widget.inicial.clamp(widget.min, widget.max);

  @override
  Widget build(BuildContext context) => Slider(
    value: _v,
    min: widget.min,
    max: widget.max,
    onChanged: (v) => setState(() => _v = v),
    onChangeEnd: widget.onEnd,
  );
}
