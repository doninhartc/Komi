import 'package:flutter/material.dart';

/// Identificação visual da área atual (RF-054, RN-034).
enum KomiArea { local, online }

class AreaBadge extends StatelessWidget {
  const AreaBadge(this.area, {super.key});
  final KomiArea area;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, label) = switch (area) {
      KomiArea.local => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        'LOCAL',
      ),
      KomiArea.online => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        'ONLINE',
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: fg,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
