import 'package:flutter/material.dart';

/// Identidade visual da Mange Flix: fundo escuro, destaque vermelho.
class AppColors {
  AppColors._();

  static const vermelho = Color(0xFFE11D2E);
  static const fundo = Color(0xFF0E0E10);
  static const superficie = Color(0xFF1A1A1F);
  static const campo = Color(0xFF24242B);
  static const textoSecundario = Color(0xFFB3B3BD);
  static const estrela = Color(0xFFFFC233);
}

class AppTheme {
  AppTheme._();

  static ThemeData get escuro {
    final esquema = ColorScheme.fromSeed(
      seedColor: AppColors.vermelho,
      brightness: Brightness.dark,
      primary: AppColors.vermelho,
      surface: AppColors.superficie,
      onSurface: const Color(0xFFF5F5F7),
    );

    final bordaCampo = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: AppColors.fundo,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.fundo,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.campo,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: bordaCampo,
        enabledBorder: bordaCampo,
        focusedBorder: bordaCampo.copyWith(
          borderSide: const BorderSide(color: AppColors.vermelho, width: 1.5),
        ),
        errorBorder: bordaCampo.copyWith(
          borderSide: BorderSide(color: Colors.red.shade300, width: 1),
        ),
        prefixIconColor: AppColors.textoSecundario,
        labelStyle: const TextStyle(color: AppColors.textoSecundario),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.vermelho,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
