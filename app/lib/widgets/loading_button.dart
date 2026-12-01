import 'package:flutter/material.dart';

/// Botão principal que mostra um indicador de carregamento durante a requisição.
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.texto,
    required this.carregando,
    required this.onPressed,
  });

  final String texto;
  final bool carregando;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: carregando ? null : onPressed,
      child: carregando
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
            )
          : Text(texto),
    );
  }
}
