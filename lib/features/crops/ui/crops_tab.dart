import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/organization.dart';
import '../../../shared/widgets/empty_state.dart';
import 'crop_viewer.dart';
import '../../../shared/icons/komi_icon.dart';

final allCropsProvider = StreamProvider<List<PageCrop>>(
  (ref) => ref.watch(cropRepositoryProvider).watchAll(),
);

final comicCropsProvider = StreamProvider.family<List<PageCrop>, int>(
  (ref, comicId) => ref.watch(cropRepositoryProvider).watchForComic(comicId),
);

/// Grade de recortes (todos ou de uma obra).
class CropGrid extends StatelessWidget {
  const CropGrid({super.key, required this.crops, this.shrinkWrap = false});
  final List<PageCrop> crops;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: shrinkWrap
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(12, 12, 12, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 160,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: crops.length,
      itemBuilder: (context, i) => InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => CropViewer(crop: crops[i])),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Image.file(
              File(crops[i].imagePath),
              fit: BoxFit.cover,
              cacheWidth: (160 * dpr).round(),
              errorBuilder: (_, _, _) =>
                  const Center(child: KomiIcon(Icons.broken_image_outlined)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Aba "Recortes" da área LOCAL (RF-029).
class CropsTab extends ConsumerWidget {
  const CropsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crops = ref.watch(allCropsProvider).value ?? const [];
    if (crops.isEmpty) {
      return const EmptyState(
        icon: Icons.crop,
        title: 'Nenhum recorte',
        message:
            'No leitor, abra o menu ⋮ e escolha "Recortar página" para '
            'guardar um trecho, um balão ou um quadro.',
      );
    }
    return CropGrid(crops: crops);
  }
}
