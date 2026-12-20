import 'package:flutter/material.dart';

import 'page_images.dart';
import '../../../shared/icons/komi_icon.dart';

/// Grade de miniaturas com navegação direta (RF-009) e escolha de capa
/// (RF-004, toque longo).
Future<void> showThumbnailsSheet(
  BuildContext context, {
  required PageImages images,
  required List<int> currentPages,
  required ValueChanged<int> onSelect,
  required ValueChanged<int>? onUseAsCover,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) {
        final count = images.document.pageCount;
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final scheme = Theme.of(context).colorScheme;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Páginas',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (onUseAsCover != null)
                    Text(
                      'Toque longo: usar como capa',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 110,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.58,
                ),
                itemCount: count,
                itemBuilder: (context, i) {
                  final current = currentPages.contains(i);
                  return InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      onSelect(i);
                    },
                    onLongPress: onUseAsCover == null
                        ? null
                        : () {
                            Navigator.pop(context);
                            onUseAsCover(i);
                          },
                    child: Column(
                      children: [
                        Expanded(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: current
                                    ? scheme.primary
                                    : Colors.transparent,
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: Image(
                                image: images.provider(
                                  i,
                                  maxWidth: (110 * dpr).round(),
                                ),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (_, _, _) => const Center(
                                  child: KomiIcon(Icons.broken_image_outlined),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontWeight: current
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: current ? scheme.primary : null,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    ),
  );
}
