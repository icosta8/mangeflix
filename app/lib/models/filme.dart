/// Filme retornado pelo endpoint GET /api/filmes/.
class Filme {
  final int id;
  final String titulo;
  final String imagem;
  final String duracao;
  final int ano;
  final double nota;

  const Filme({
    required this.id,
    required this.titulo,
    required this.imagem,
    required this.duracao,
    required this.ano,
    required this.nota,
  });

  factory Filme.fromJson(Map<String, dynamic> json) {
    return Filme(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      imagem: json['imagem'] as String,
      duracao: json['duracao'] as String,
      ano: json['ano'] as int,
      nota: (json['nota'] as num).toDouble(),
    );
  }
}
