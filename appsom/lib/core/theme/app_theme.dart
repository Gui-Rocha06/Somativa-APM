import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  /// Tema escuro do ViceFlix.
  ///
  /// [fontesGoogle] carrega a Montserrat pela internet; os testes passam
  /// `false` para não depender de rede.
  static ThemeData criar({bool fontesGoogle = true}) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.fundo,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.rosa,
        onPrimary: Colors.white,
        secondary: AppColors.dourado,
        onSecondary: AppColors.fundo,
        surface: AppColors.cartao,
        onSurface: AppColors.texto,
        error: AppColors.erro,
      ),
    );

    final textoBase = fontesGoogle
        ? GoogleFonts.montserratTextTheme(base.textTheme)
        : base.textTheme;
    final texto = textoBase.apply(
      bodyColor: AppColors.texto,
      displayColor: AppColors.texto,
    );

    final bordaCampo = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.borda),
    );

    return base.copyWith(
      textTheme: texto,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.fundo,
        foregroundColor: AppColors.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: texto.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      cardTheme: CardTheme(
        color: AppColors.cartao,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.borda),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cartao,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: const TextStyle(color: AppColors.textoSecundario),
        hintStyle: const TextStyle(color: AppColors.textoApagado),
        prefixIconColor: AppColors.textoSecundario,
        suffixIconColor: AppColors.textoSecundario,
        border: bordaCampo,
        enabledBorder: bordaCampo,
        focusedBorder: bordaCampo.copyWith(
          borderSide: const BorderSide(color: AppColors.rosa, width: 1.6),
        ),
        errorBorder: bordaCampo.copyWith(
          borderSide: const BorderSide(color: AppColors.erro),
        ),
        focusedErrorBorder: bordaCampo.copyWith(
          borderSide: const BorderSide(color: AppColors.erro, width: 1.6),
        ),
        errorStyle: const TextStyle(color: AppColors.erro),
        errorMaxLines: 3,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.dourado,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.texto,
          minimumSize: const Size(0, 52),
          side: const BorderSide(color: AppColors.borda),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.cartaoElevado,
        contentTextStyle: texto.bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.cartao,
        indicatorColor: AppColors.rosa.withValues(alpha: 0.22),
        surfaceTintColor: Colors.transparent,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: estados.contains(WidgetState.selected)
                ? AppColors.rosa
                : AppColors.textoSecundario,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (estados) => IconThemeData(
            color: estados.contains(WidgetState.selected)
                ? AppColors.rosa
                : AppColors.textoSecundario,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.cartao,
        selectedColor: AppColors.rosa.withValues(alpha: 0.25),
        side: const BorderSide(color: AppColors.borda),
        labelStyle: const TextStyle(
          color: AppColors.texto,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.rosa),
      dialogTheme: DialogTheme(
        backgroundColor: AppColors.cartao,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.borda),
    );
  }
}
