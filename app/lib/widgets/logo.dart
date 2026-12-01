import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Logotipo "Mange Flix" com ícone de play.
class Logo extends StatelessWidget {
  const Logo({super.key, this.tamanho = 32, this.horizontal = false});

  final double tamanho;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final icone = Container(
      width: tamanho * 1.3,
      height: tamanho * 1.3,
      decoration: BoxDecoration(
        color: AppColors.vermelho,
        borderRadius: BorderRadius.circular(tamanho * 0.35),
      ),
      child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: tamanho),
    );

    final texto = Text.rich(
      TextSpan(
        style: TextStyle(fontSize: tamanho * 0.9, fontWeight: FontWeight.w800, height: 1),
        children: const [
          TextSpan(text: 'Mange ', style: TextStyle(color: Colors.white)),
          TextSpan(text: 'Flix', style: TextStyle(color: AppColors.vermelho)),
        ],
      ),
    );

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [icone, SizedBox(width: tamanho * 0.35), texto],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [icone, SizedBox(height: tamanho * 0.5), texto],
    );
  }
}
