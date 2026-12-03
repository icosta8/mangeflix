import 'package:flutter/foundation.dart';

/// Endereço do backend Django.
///
/// - Emulador Android: o PC é acessado por 10.0.2.2.
/// - Windows, Web e simulador iOS: 127.0.0.1.
/// - Celular físico: rode com `--dart-define=API_URL=http://<IP-do-PC>:8000`
///   e inicie o Django com `python manage.py runserver 0.0.0.0:8000`.
/// - Site publicado (`flutter build web`): o próprio Django serve as telas,
///   então a API fica no mesmo endereço da página (ex.: Railway).
class ApiConfig {
  ApiConfig._();

  static const String _urlDefinida = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_urlDefinida.isNotEmpty) return _urlDefinida;
    if (kIsWeb && kReleaseMode) return Uri.base.origin;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  static Uri uri(String caminho) => Uri.parse('$baseUrl$caminho');

  static const Duration timeout = Duration(seconds: 10);
}
