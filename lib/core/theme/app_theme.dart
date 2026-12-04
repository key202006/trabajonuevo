import 'package:flutter/material.dart';

/// Paleta y estilos globales de la aplicación.
class AppTheme {
  static const Color primario = Color(0xFF0F766E); // verde azulado
  static const Color primarioOscuro = Color(0xFF134E4A);
  static const Color acento = Color(0xFFF59E0B); // ámbar
  static const Color fondo = Color(0xFFF3F6F5);
  static const Color peligro = Color(0xFFDC2626);

  static ThemeData get tema {
    final esquema = ColorScheme.fromSeed(seedColor: primario);

    OutlineInputBorder borde(Color color, [double ancho = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: ancho),
      );
    }

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: fondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: primario,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: borde(Colors.grey.shade300),
        enabledBorder: borde(Colors.grey.shade300),
        focusedBorder: borde(primario, 2),
        errorBorder: borde(peligro),
        focusedErrorBorder: borde(peligro, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primario,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: acento,
        foregroundColor: Colors.black87,
      ),
    );
  }
}
