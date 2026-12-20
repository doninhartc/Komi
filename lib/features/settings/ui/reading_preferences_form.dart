import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/reader_settings.dart';
import '../../../domain/enums/enums.dart';
import '../../reader/application/reader_providers.dart';
import '../../../shared/icons/komi_icon.dart';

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
        SwitchListTile(
          title: const Text('Bubble Zoom'),
          subtitle: const Text('Cada balão salta da página, um por vez'),
          value: settings.bubbleZoomEnabled,
          onChanged: (v) => save(settings.copyWith(bubbleZoomEnabled: v)),
        ),
        if (settings.bubbleZoomEnabled) ...[
          section(
            'Sensibilidade da detecção (menos balões ↔ mais balões)',
            _TuningSlider(
              inicial:
                  ref.watch(bubbleTuningProvider).value?.sensibilidade ?? 0.5,
              onEnd: (v) => _saveTuning(ref, sensibilidade: v),
            ),
          ),
          section(
            'Tamanho do balão que salta (mais perto do original ↔ maior)',
            _TuningSlider(
              inicial: ref.watch(bubbleTuningProvider).value?.fatorSalto ?? 2.0,
              min: 1.1,
              max: maxFatorSalto,
              mostrarPorcento: true,
              onEnd: (v) => _saveTuning(ref, fatorSalto: v),
            ),
          ),
        ],
        section(
          'Direção de leitura',
          SegmentedButton<ReadingDirection>(
            segments: const [
              ButtonSegment(
                value: ReadingDirection.ltr,
                icon: KomiIcon(Icons.arrow_forward),
                label: Text('Esq. → dir.'),
              ),
              ButtonSegment(
                value: ReadingDirection.rtl,
                icon: KomiIcon(Icons.arrow_back),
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
                icon: KomiIcon(Icons.crop_portrait),
                label: Text('Única'),
              ),
              ButtonSegment(
                value: PageMode.double,
                icon: KomiIcon(Icons.menu_book_outlined),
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
          subtitle: const Text('Volume + avança, − volta'),
          value: settings.volumeKeysEnabled,
          onChanged: (v) => save(settings.copyWith(volumeKeysEnabled: v)),
        ),
      ],
    );
  }
}

void _saveTuning(
  WidgetRef ref, {
  double? sensibilidade,
  double? margem,
  double? fatorSalto,
}) {
  final atual = ref.read(bubbleTuningProvider).value ?? const BubbleTuning();
  ref
      .read(preferencesRepositoryProvider)
      .set(
        bubbleTuningPrefKey,
        atual
            .copyWith(
              sensibilidade: sensibilidade,
              margem: margem,
              fatorSalto: fatorSalto,
            )
            .encode(),
      );
}

/// Barra que mostra o valor na hora e só grava ao soltar.
class _TuningSlider extends StatefulWidget {
  const _TuningSlider({
    required this.inicial,
    required this.onEnd,
    this.min = 0,
    this.max = 1,
    this.mostrarPorcento = false,
  });
  final bool mostrarPorcento;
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
  Widget build(BuildContext context) {
    final slider = Slider(
      value: _v,
      min: widget.min,
      max: widget.max,
      onChanged: (v) => setState(() => _v = v),
      onChangeEnd: widget.onEnd,
    );
    if (!widget.mostrarPorcento) return slider;
    return Row(
      children: [
        Expanded(child: slider),
        SizedBox(width: 56, child: Text('${(_v * 100).round()}%')),
      ],
    );
  }
}
