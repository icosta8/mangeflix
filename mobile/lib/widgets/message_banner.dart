import 'package:flutter/material.dart';

/// Caixa de mensagem exibida acima do formulário (erro ou sucesso).
class MessageBanner extends StatelessWidget {
  const MessageBanner({super.key, required this.mensagem, this.sucesso = false});

  final String mensagem;
  final bool sucesso;

  @override
  Widget build(BuildContext context) {
    final cor = sucesso ? Colors.green.shade400 : Colors.red.shade300;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cor.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(sucesso ? Icons.check_circle_outline : Icons.error_outline, color: cor),
          const SizedBox(width: 10),
          Expanded(child: Text(mensagem, style: TextStyle(color: cor, height: 1.35))),
        ],
      ),
    );
  }
}
