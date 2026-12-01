import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/filme.dart';

/// Erro amigável para exibir ao usuário.
class ApiException implements Exception {
  final String mensagem;
  final bool sessaoExpirada;

  const ApiException(this.mensagem, {this.sessaoExpirada = false});

  @override
  String toString() => mensagem;
}

/// Comunicação com a API Django REST Framework.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _jsonHeaders = {'Content-Type': 'application/json; charset=utf-8'};

  /// POST /api/token/ — retorna o token JWT de acesso.
  Future<String> login(String usuario, String senha) async {
    final resposta = await _enviar(() => _client.post(
          ApiConfig.uri('/api/token/'),
          headers: _jsonHeaders,
          body: jsonEncode({'username': usuario, 'password': senha}),
        ));
    final corpo = _decodificar(resposta);

    if (resposta.statusCode == 200) return corpo['access'] as String;
    if (resposta.statusCode == 401) {
      throw const ApiException('Usuário ou senha incorretos.');
    }
    throw ApiException(_extrairErro(corpo, 'Não foi possível fazer login.'));
  }

  /// POST /api/usuarios/cadastro/ — cadastra um novo usuário.
  Future<void> cadastrar({
    required String usuario,
    required String email,
    required String senha,
    required String confirmacao,
  }) async {
    final resposta = await _enviar(() => _client.post(
          ApiConfig.uri('/api/usuarios/cadastro/'),
          headers: _jsonHeaders,
          body: jsonEncode({
            'username': usuario,
            'email': email,
            'password': senha,
            'password2': confirmacao,
          }),
        ));
    if (resposta.statusCode == 201) return;
    throw ApiException(
      _extrairErro(_decodificar(resposta), 'Não foi possível concluir o cadastro.'),
    );
  }

  /// GET /api/filmes/ — lista os filmes (exige o token JWT).
  Future<List<Filme>> listarFilmes(String token) async {
    final resposta = await _enviar(() => _client.get(
          ApiConfig.uri('/api/filmes/'),
          headers: {'Authorization': 'Bearer $token'},
        ));

    if (resposta.statusCode == 401) {
      throw const ApiException(
        'Sua sessão expirou. Faça login novamente.',
        sessaoExpirada: true,
      );
    }
    if (resposta.statusCode != 200) {
      throw ApiException('Erro ao carregar os filmes (código ${resposta.statusCode}).');
    }
    final lista = jsonDecode(utf8.decode(resposta.bodyBytes)) as List<dynamic>;
    return lista.map((e) => Filme.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ---------------------------------------------------------------------------

  /// Executa a requisição tratando falhas de rede e tempo esgotado.
  Future<http.Response> _enviar(Future<http.Response> Function() requisicao) async {
    try {
      return await requisicao().timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const ApiException(
        'O servidor demorou para responder. Verifique se a API está rodando.',
      );
    } on http.ClientException {
      throw ApiException(
        'Não foi possível conectar à API (${ApiConfig.baseUrl}). '
        'Verifique sua conexão e se o servidor está ligado.',
      );
    }
  }

  Map<String, dynamic> _decodificar(http.Response resposta) {
    try {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      return dados is Map<String, dynamic> ? dados : {};
    } on FormatException {
      return {};
    }
  }

  /// Converte o formato de erro do DRF ({"campo": ["msg"]}) em um texto legível.
  String _extrairErro(Map<String, dynamic> corpo, String padrao) {
    const nomes = {
      'username': 'Usuário',
      'email': 'E-mail',
      'password': 'Senha',
      'password2': 'Confirmação',
    };
    final mensagens = <String>[];
    corpo.forEach((campo, valor) {
      final textos = valor is List ? valor.map((e) => '$e') : ['$valor'];
      final prefixo = nomes[campo];
      for (final t in textos) {
        mensagens.add(prefixo == null ? t : '$prefixo: $t');
      }
    });
    return mensagens.isEmpty ? padrao : mensagens.join('\n');
  }
}
