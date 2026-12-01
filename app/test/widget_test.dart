import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mange_flix/models/filme.dart';
import 'package:mange_flix/screens/login_screen.dart';
import 'package:mange_flix/screens/movies_screen.dart';
import 'package:mange_flix/services/api_service.dart';
import 'package:mange_flix/theme/app_theme.dart';

const _filmesJson = [
  {
    'id': 1,
    'titulo': 'A Viagem de Chihiro',
    'imagem': 'https://exemplo.com/chihiro.jpg',
    'duracao': '2 horas',
    'ano': 2004,
    'nota': 5.0,
  },
  {
    'id': 2,
    'titulo': 'Ponyo',
    'imagem': 'https://exemplo.com/ponyo.jpg',
    'duracao': '2.3 horas',
    'ano': 2006,
    'nota': 3.0,
  },
];

/// API falsa que imita as respostas do backend Django.
ApiService _apiFalsa() {
  return ApiService(
    client: MockClient((req) async {
      final json = {'content-type': 'application/json; charset=utf-8'};
      if (req.url.path == '/api/token/') {
        final corpo = jsonDecode(req.body) as Map<String, dynamic>;
        if (corpo['password'] == 'certa') {
          return http.Response(jsonEncode({'access': 'tok', 'refresh': 'r'}), 200, headers: json);
        }
        return http.Response(jsonEncode({'detail': 'invalido'}), 401, headers: json);
      }
      if (req.url.path == '/api/filmes/') {
        if (req.headers['Authorization'] != 'Bearer tok') {
          return http.Response('{}', 401, headers: json);
        }
        return http.Response(jsonEncode(_filmesJson), 200, headers: json);
      }
      if (req.url.path == '/api/usuarios/cadastro/') {
        return http.Response.bytes(
          utf8.encode(jsonEncode({'username': ['Um usuário com este nome já existe.']})),
          400,
          headers: json,
        );
      }
      return http.Response('', 404);
    }),
  );
}

Widget _app(Widget home) => MaterialApp(theme: AppTheme.escuro, home: home);

void main() {
  test('Filme.fromJson converte os campos da API', () {
    final f = Filme.fromJson(_filmesJson.first);
    expect(f.titulo, 'A Viagem de Chihiro');
    expect(f.ano, 2004);
    expect(f.nota, 5.0);
  });

  test('cadastro exibe a mensagem de erro do backend', () async {
    expect(
      () => _apiFalsa().cadastrar(usuario: 'x', email: 'x@x.com', senha: 'a', confirmacao: 'a'),
      throwsA(isA<ApiException>().having(
          (e) => e.mensagem, 'mensagem', contains('Usuário: Um usuário com este nome já existe.'))),
    );
  });

  testWidgets('login valida campos vazios', (tester) async {
    await tester.pumpWidget(_app(LoginScreen(api: _apiFalsa())));
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Informe seu usuário'), findsOneWidget);
    expect(find.text('Informe sua senha'), findsOneWidget);
  });

  testWidgets('login com senha errada mostra mensagem', (tester) async {
    await tester.pumpWidget(_app(LoginScreen(api: _apiFalsa())));
    await tester.enterText(find.byType(TextFormField).at(0), 'joao');
    await tester.enterText(find.byType(TextFormField).at(1), 'errada');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Usuário ou senha incorretos.'), findsOneWidget);
  });

  testWidgets('login correto abre o catálogo com os filmes', (tester) async {
    await tester.pumpWidget(_app(LoginScreen(api: _apiFalsa())));
    await tester.enterText(find.byType(TextFormField).at(0), 'joao');
    await tester.enterText(find.byType(TextFormField).at(1), 'certa');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.text('Catálogo de Filmes'), findsOneWidget);
    expect(find.text('A Viagem de Chihiro'), findsOneWidget);
    expect(find.text('Ponyo'), findsOneWidget);
    expect(find.text('2004'), findsOneWidget);
    expect(find.text('2.3 horas'), findsOneWidget);
  });

  testWidgets('busca filtra os filmes pelo título', (tester) async {
    await tester.pumpWidget(_app(MoviesScreen(token: 'tok', usuario: 'joao', api: _apiFalsa())));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'pon');
    await tester.pump();
    expect(find.text('Ponyo'), findsOneWidget);
    expect(find.text('A Viagem de Chihiro'), findsNothing);
  });

  testWidgets('token inválido volta para o login', (tester) async {
    await tester.pumpWidget(_app(MoviesScreen(token: 'expirado', usuario: 'joao', api: _apiFalsa())));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Sua sessão expirou. Faça login novamente.'), findsOneWidget);
  });
}
