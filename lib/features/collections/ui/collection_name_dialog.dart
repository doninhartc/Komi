import 'package:flutter/material.dart';

/// Pede um nome (coleção, série). Retorna `null` se cancelado.
Future<String?> showCollectionNameDialog(
  BuildContext context, {
  String? initial,
  String title = 'Nova coleção',
}) => showDialog<String>(
  context: context,
  builder: (_) => _NameDialog(initial: initial, title: title),
);

/// O diálogo é dono do controlador e só o descarta ao sair da árvore —
/// descartá-lo ao fechar quebraria a animação de saída.
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial, required this.title});
  final String? initial;
  final String title;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final v = _controller.text.trim();
    if (v.isNotEmpty) Navigator.pop(context, v);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Nome',
          border: OutlineInputBorder(),
          filled: false,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Salvar')),
      ],
    );
  }
}
