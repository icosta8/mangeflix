import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_layout.dart';
import '../widgets/loading_button.dart';
import '../widgets/message_banner.dart';
import '../widgets/password_field.dart';

/// Cadastro de novo usuário (POST /api/usuarios/cadastro/).
/// Ao concluir, volta para o login devolvendo o nome de usuário criado.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key, this.api});

  final ApiService? api;

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmacaoController = TextEditingController();
  late final ApiService _api = widget.api ?? ApiService();

  bool _carregando = false;
  String? _erro;

  static final _regexEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _usuarioController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmacaoController.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });

    final usuario = _usuarioController.text.trim();
    try {
      await _api.cadastrar(
        usuario: usuario,
        email: _emailController.text.trim(),
        senha: _senhaController.text,
        confirmacao: _confirmacaoController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(usuario);
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      mostrarVoltar: true,
      titulo: 'Crie sua conta',
      subtitulo: 'Cadastre-se e comece a assistir',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_erro != null) ...[
              MessageBanner(mensagem: _erro!),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _usuarioController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Usuário',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) {
                final valor = v?.trim() ?? '';
                if (valor.isEmpty) return 'Informe um nome de usuário';
                if (valor.contains(' ')) return 'O usuário não pode ter espaços';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (v) =>
                  _regexEmail.hasMatch(v?.trim() ?? '') ? null : 'Informe um e-mail válido',
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: _senhaController,
              validator: (v) =>
                  (v == null || v.length < 8) ? 'A senha deve ter pelo menos 8 caracteres' : null,
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: _confirmacaoController,
              label: 'Confirmar senha',
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _cadastrar(),
              validator: (v) =>
                  v != _senhaController.text ? 'As senhas não conferem' : null,
            ),
            const SizedBox(height: 8),
            const Text(
              'Use 8+ caracteres, misturando letras e números.',
              style: TextStyle(color: AppColors.textoSecundario, fontSize: 12),
            ),
            const SizedBox(height: 24),
            LoadingButton(texto: 'Cadastrar', carregando: _carregando, onPressed: _cadastrar),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Já possui uma conta?',
                    style: TextStyle(color: AppColors.textoSecundario)),
                TextButton(
                  onPressed: _carregando ? null : () => Navigator.of(context).pop(),
                  child: const Text('Entrar', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
