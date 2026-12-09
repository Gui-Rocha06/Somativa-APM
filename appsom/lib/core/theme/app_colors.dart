import 'package:flutter/material.dart';

/// Paleta do ViceFlix: pôr do sol neon sobre o roxo da noite em Vice City.
class AppColors {
  AppColors._();

  static const Color fundo = Color(0xFF120B24);
  static const Color cartao = Color(0xFF1E1438);
  static const Color cartaoElevado = Color(0xFF2A1D4D);
  static const Color vidro = Color(0xBF1E1438); // rgba(30,20,56,0.75)
  static const Color borda = Color(0x29FFFFFF);

  static const Color rosa = Color(0xFFF06292);
  static const Color rosaSuave = Color(0xFFE8729B);
  static const Color laranja = Color(0xFFFFB773);
  static const Color dourado = Color(0xFFFFD180);
  static const Color roxoNeon = Color(0xFF8E5CF7);

  static const Color texto = Color(0xFFF7F1FF);
  static const Color textoSecundario = Color(0xFFB9ABDA);
  static const Color textoApagado = Color(0xFF8576A8);

  static const Color erro = Color(0xFFFF6B81);
  static const Color sucesso = Color(0xFF6EE7B7);

  /// Gradiente dos botões principais (#E8729B → #FFB773).
  static const LinearGradient gradienteBotao = LinearGradient(
    colors: [rosaSuave, laranja],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// Gradiente de pôr do sol usado em destaques e no avatar.
  static const LinearGradient gradientePorDoSol = LinearGradient(
    colors: [roxoNeon, rosa, laranja],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Escurece a parte de baixo dos pôsteres para o texto ficar legível.
  static const LinearGradient sombraPoster = LinearGradient(
    colors: [Color(0x00120B24), Color(0xCC120B24), fundo],
    stops: [0.35, 0.75, 1],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
