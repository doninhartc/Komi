import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../data/providers.dart';
import '../../../domain/usecases/organize_library.dart';

/// Depois de importar, põe cada obra copiada pelo app na pasta da sua série.
/// Nunca atrapalha a importação: qualquer erro é ignorado.
Future<void> autoOrganizeImported(WidgetRef ref) async {
  try {
    final dir = p.join(
      (await getApplicationSupportDirectory()).path,
      'imported',
    );
    final comics = await ref.read(comicRepositoryProvider).getLocal();
    final plano = planImportedOrganization(comics, dir);
    if (plano.isNotEmpty) await ref.read(organizeLibraryProvider).run(plano);
  } catch (_) {}
}
