import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../theme/app_theme.dart';

/// Card de um filme: pôster, título, duração, ano e nota.
class MovieCard extends StatelessWidget {
  const MovieCard({super.key, required this.filme});

  final Filme filme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Poster(url: filme.imagem),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filme.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  _Info(icone: Icons.schedule, texto: filme.duracao),
                  const SizedBox(height: 6),
                  _Info(icone: Icons.calendar_today_outlined, texto: '${filme.ano}'),
                  const SizedBox(height: 14),
                  _Nota(nota: filme.nota),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.url});

  final String url;

  static const double _largura = 110;
  static const double _altura = 160;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _largura,
      height: _altura,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        semanticLabel: 'Pôster do filme',
        // No Flutter Web, usa <img> quando o site da imagem não permite CORS.
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        loadingBuilder: (context, child, progresso) {
          if (progresso == null) return child;
          return Container(
            color: AppColors.campo,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, erro, stack) => Container(
          color: AppColors.campo,
          alignment: Alignment.center,
          child: const Icon(Icons.movie_outlined, size: 40, color: AppColors.textoSecundario),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icone, size: 16, color: AppColors.textoSecundario),
        const SizedBox(width: 6),
        Flexible(
          child: Text(texto, style: const TextStyle(color: AppColors.textoSecundario)),
        ),
      ],
    );
  }
}

/// Nota exibida com estrelas (escala de 0 a 5) e o valor numérico.
class _Nota extends StatelessWidget {
  const _Nota({required this.nota});

  final double nota;

  @override
  Widget build(BuildContext context) {
    final estrelas = List.generate(5, (i) {
      final IconData icone;
      if (nota >= i + 1) {
        icone = Icons.star_rounded;
      } else if (nota > i) {
        icone = Icons.star_half_rounded;
      } else {
        icone = Icons.star_outline_rounded;
      }
      return Icon(icone, size: 18, color: AppColors.estrela);
    });

    return Semantics(
      label: 'Nota ${nota.toStringAsFixed(1)} de 5',
      child: Row(
        children: [
          ...estrelas,
          const SizedBox(width: 6),
          Text(
            nota.toStringAsFixed(1),
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.estrela),
          ),
        ],
      ),
    );
  }
}
