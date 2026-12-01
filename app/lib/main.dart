import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MangeFlixApp());
}

class MangeFlixApp extends StatelessWidget {
  const MangeFlixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mange Flix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.escuro,
      home: const LoginScreen(),
    );
  }
}
