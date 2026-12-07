import 'package:flutter/material.dart';

/// Cores da identidade de Isto é Galego (as mesmas que web/css/estilos.css).
class Cores {
  static const atlantico = Color(0xFF0E2A47);
  static const atlantico2 = Color(0xFF1C3C60);
  static const atlantico3 = Color(0xFF2C4A6B);
  static const bandeira = Color(0xFF0B63CE);
  static const millo = Color(0xFFFFC93C);
  static const bretema = Color(0xFFEEF3F8);
  static const branco = Color(0xFFFFFFFF);
  static const lousa = Color(0xFF4A5B6E);
  static const lina = Color(0xFFD5DEE8);
  static const ceo = Color(0xFFCFE3FF);

  static Color desdeHex(String hex) =>
      Color(int.parse(hex.replaceFirst('#', ''), radix: 16) | 0xFF000000);
}

const fonteTitulos = 'VilaMorena';
const fonteTexto = 'Atkinson';

ThemeData temaIstoEGalego() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: fonteTexto,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Cores.bandeira,
      primary: Cores.bandeira,
      onPrimary: Cores.branco,
      secondary: Cores.millo,
      onSecondary: Cores.atlantico,
      surface: Cores.bretema,
      onSurface: Cores.atlantico,
    ),
    scaffoldBackgroundColor: Cores.bretema,
  );
  // Texto mínimo de 17 pt, interliñado amplo: a queixa das apps de 2015 era que non se lía.
  final texto = base.textTheme.apply(bodyColor: Cores.atlantico, displayColor: Cores.atlantico);
  return base.copyWith(
    textTheme: texto.copyWith(
      displaySmall: const TextStyle(fontFamily: fonteTitulos, fontSize: 40, height: 1.1, color: Cores.atlantico),
      headlineMedium: const TextStyle(fontFamily: fonteTitulos, fontSize: 30, height: 1.15, color: Cores.atlantico),
      headlineSmall: const TextStyle(fontFamily: fonteTitulos, fontSize: 24, height: 1.15, color: Cores.atlantico),
      titleMedium: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.3, color: Cores.atlantico),
      bodyLarge: const TextStyle(fontSize: 18, height: 1.6, color: Cores.atlantico),
      bodyMedium: const TextStyle(fontSize: 17, height: 1.5, color: Cores.atlantico),
      bodySmall: const TextStyle(fontSize: 15, height: 1.4, color: Cores.lousa),
      labelLarge: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Cores.bretema,
      foregroundColor: Cores.atlantico,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Cores.branco,
      indicatorColor: Cores.ceo,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontFamily: fonteTexto, fontSize: 14, fontWeight: FontWeight.w700, color: Cores.atlantico),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: fonteTexto, fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
