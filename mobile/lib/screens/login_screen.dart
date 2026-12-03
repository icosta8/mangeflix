import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_layout.dart';
import '../widgets/loading_button.dart';
import '../widgets/message_banner.dart';
import '../widgets/password_field.dart';
import 'cadastro_screen.dart';
import 'movies_screen.dart';

/// Tela inicial: login com usuário e senha (POST /api/token/).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.api, this.mensagemInicial});

  final ApiService? api;

  /// Mensagem exibida ao abrir a tela (ex.: sessão expirada).
  final String? mensagemInicial;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioController = TextEditingController();
  final _senhaController = TextEditingController();
  late final ApiService _api = widget.api ?? ApiService();

  bool _carregando = false;
  String? _erro;
  String? _sucesso;

  @override
  void initState() {
    super.initState();
    _erro = widget.mensagemInicial;
  }

  @override
  void dispose() {
    _usuarioController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _carregando = true;
      _erro = null;
      _sucesso = null;
    });

    final usuario = _usuarioController.text.trim();
    try {
      final token = await _api.login(usuario, _senhaController.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MoviesScreen(token: token, usuario: usuario, api: _api),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _abrirCadastro() async {
    final usuarioCriado = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => CadastroScreen(api: _api)),
    );
    if (usuarioCriado != null && mounted) {
      setState(() {
        _usuarioController.text = usuarioCriado;
        _senhaController.clear();
        _erro = null;
        _sucesso = 'Conta criada com sucesso! Digite sua senha para entrar.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      titulo: 'Bem-vindo de volta',
      subtitulo: 'Faça login para acessar o catálogo de filmes',
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_erro != null) ...[
                MessageBanner(mensagem: _erro!),
                const SizedBox(height: 16),
              ],
              if (_sucesso != null) ...[
                MessageBanner(mensagem: _sucesso!, sucesso: true),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _usuarioController,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                decoration: const InputDecoration(
                  labelText: 'Usuário',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe seu usuário' : null,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _senhaController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _entrar(),
                validator: (v) => (v == null || v.isEmpty) ? 'Informe sua senha' : null,
              ),
              const SizedBox(height: 24),
              LoadingButton(texto: 'Entrar', carregando: _carregando, onPressed: _entrar),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('Não tem uma conta?',
                      style: TextStyle(color: AppColors.textoSecundario)),
                  TextButton(
                    onPressed: _carregando ? null : _abrirCadastro,
                    child: const Text('Cadastre-se',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
