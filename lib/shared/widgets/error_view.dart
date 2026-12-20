import 'package:flutter/material.dart';

import '../../core/errors/user_message.dart';
import '../icons/komi_icon.dart';

/// Erro amigável com a ação "Tentar de novo" (em vez da exceção crua).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const KomiIcon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                Text(userMessage(error), textAlign: TextAlign.center),
                if (onRetry != null) ...[
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Tentar de novo'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
