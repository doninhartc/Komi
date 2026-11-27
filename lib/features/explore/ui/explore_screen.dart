import 'package:flutter/material.dart';

import '../../../app/shells/area_badge.dart';
import '../../../shared/widgets/empty_state.dart';

/// Área ONLINE — Explorar e ler (seção 13). O catálogo, as fontes e a leitura
/// online chegam nas Fases 7 a 9; a área já existe na navegação (RF-054).
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('Explorar'),
            SizedBox(width: 8),
            AreaBadge(KomiArea.online),
          ],
        ),
      ),
      body: const EmptyState(
        icon: Icons.travel_explore,
        title: 'Catálogo online em breve',
        message:
            'Aqui você vai pesquisar e ler mangás, manhwas, manhuas e HQs '
            'de fontes compatíveis e autorizadas, com prioridade para o '
            'português. Sua biblioteca local continua funcionando sem internet.',
      ),
    );
  }
}
