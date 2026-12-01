import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/logo.dart';
import '../widgets/movie_card.dart';
import 'login_screen.dart';

/// Catálogo de filmes. Consulta GET /api/filmes/ sempre que a tela é carregada
/// (initState), então os dados vêm da API também após reiniciar o app.
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key, required this.token, required this.usuario, this.api});

  final String token;
  final String usuario;
  final ApiService? api;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  late final ApiService _api = widget.api ?? ApiService();
  final _buscaController = TextEditingController();

  List<Filme> _filmes = [];
  bool _carregando = true;
  String? _erro;
  String _busca = '';

  @override
  void initState() {
    super.initState();
    _carregarFilmes();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _carregarFilmes() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final filmes = await _api.listarFilmes(widget.token);
      if (!mounted) return;
      setState(() => _filmes = filmes);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.sessaoExpirada) {
        _sair(mensagem: e.mensagem);
        return;
      }
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _sair({String? mensagem}) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen(api: _api, mensagemInicial: mensagem)),
      (_) => false,
    );
  }

  List<Filme> get _filmesFiltrados {
    if (_busca.isEmpty) return _filmes;
    final termo = _busca.toLowerCase();
    return _filmes.where((f) => f.titulo.toLowerCase().contains(termo)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Logo(tamanho: 22, horizontal: true),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _carregando ? null : _carregarFilmes,
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => _sair(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: _conteudo(),
          ),
        ),
      ),
    );
  }

  Widget _conteudo() {
    if (_carregando && _filmes.isEmpty) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Carregando filmes...', style: TextStyle(color: AppColors.textoSecundario)),
        ],
      );
    }

    if (_erro != null && _filmes.isEmpty) {
      return _EstadoVazio(
        icone: Icons.cloud_off_outlined,
        titulo: 'Não foi possível carregar os filmes',
        descricao: _erro!,
        acao: FilledButton.icon(
          onPressed: _carregarFilmes,
          icon: const Icon(Icons.refresh),
          label: const Text('Tentar novamente'),
          style: FilledButton.styleFrom(minimumSize: const Size(200, 48)),
        ),
      );
    }

    final filmes = _filmesFiltrados;

    return RefreshIndicator(
      onRefresh: _carregarFilmes,
      color: AppColors.vermelho,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: filmes.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, i) {
          if (i == 0) return _cabecalho(filmes.length);
          return MovieCard(filme: filmes[i - 1]);
        },
      ),
    );
  }

  Widget _cabecalho(int quantidade) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Olá, ${widget.usuario}!',
          style: const TextStyle(color: AppColors.textoSecundario, fontSize: 15),
        ),
        const SizedBox(height: 4),
        const Text(
          'Catálogo de Filmes',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _buscaController,
          onChanged: (v) => setState(() => _busca = v.trim()),
          decoration: InputDecoration(
            hintText: 'Buscar filme pelo título',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _busca.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _buscaController.clear();
                      setState(() => _busca = '');
                    },
                  ),
          ),
        ),
        if (_carregando) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(minHeight: 2),
        ],
        if (_erro != null) ...[
          const SizedBox(height: 12),
          Text(_erro!, style: TextStyle(color: Colors.red.shade300)),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Container(width: 4, height: 20, color: AppColors.vermelho),
            const SizedBox(width: 8),
            Text(
              _busca.isEmpty ? 'Filmes em destaque' : 'Resultados da busca',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text('$quantidade ${quantidade == 1 ? 'filme' : 'filmes'}',
                style: const TextStyle(color: AppColors.textoSecundario)),
          ],
        ),
        if (quantidade == 0) ...[
          const SizedBox(height: 40),
          _EstadoVazio(
            icone: Icons.search_off,
            titulo: _busca.isEmpty ? 'Nenhum filme cadastrado' : 'Nenhum filme encontrado',
            descricao: _busca.isEmpty
                ? 'Importe os filmes no backend com "python manage.py importar_filmes".'
                : 'Tente buscar por outro título.',
          ),
        ],
      ],
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  const _EstadoVazio({
    required this.icone,
    required this.titulo,
    required this.descricao,
    this.acao,
  });

  final IconData icone;
  final String titulo;
  final String descricao;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 56, color: AppColors.textoSecundario),
          const SizedBox(height: 16),
          Text(titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(descricao,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textoSecundario, height: 1.4)),
          if (acao != null) ...[const SizedBox(height: 24), acao!],
        ],
      ),
    );
  }
}
