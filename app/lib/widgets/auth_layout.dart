import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'logo.dart';

/// Estrutura comum das telas de login e cadastro: logo, título e formulário
/// centralizado com largura máxima (fica bom no celular, tablet e web).
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.child,
    this.mostrarVoltar = false,
  });

  final String titulo;
  final String subtitulo;
  final Widget child;
  final bool mostrarVoltar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: mostrarVoltar ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Logo(tamanho: 36),
                  const SizedBox(height: 32),
                  Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitulo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textoSecundario),
                  ),
                  const SizedBox(height: 28),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
