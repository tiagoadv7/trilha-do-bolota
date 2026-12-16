import 'package:flutter/material.dart';

// Mesma paleta do FinançasApp.
const Color primaryColor = Color(0xFF00B7FF);
const Color barraClara = Color(0xFF00344E);
const Color barraEscura = Color(0xFF001F3F);
const Color successColor = Color(0xFF10B981);
const Color expenseColor = Color(0xFFF43F5E);
const Color moedaColor = Color(0xFFF8C800);

/// Azul-marinho: texto sobre os botões azuis e amarelos.
const Color tinta = barraClara;

extension CoresDoTema on BuildContext {
  bool get escuro => Theme.of(this).brightness == Brightness.dark;
  Color get texto => Theme.of(this).colorScheme.onSurface;
  Color get textoSuave => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get cartao => Theme.of(this).cardTheme.color!;
  Color get destaque =>
      escuro ? const Color(0xFF60A5FA) : const Color(0xFF006C9C);
  Color get fundoCerto =>
      escuro ? const Color(0xFF065F46) : const Color(0xFFD1FAE5);
  Color get fundoQuase =>
      escuro ? const Color(0xFF7C2D12) : const Color(0xFFFFEDD5);
}

ThemeData criarTema(Brightness brilho) {
  final escuro = brilho == Brightness.dark;
  final titulo = escuro ? const Color(0xFF60A5FA) : const Color(0xFF006C9C);
  OutlineInputBorder borda([BorderSide lado = BorderSide.none]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: lado,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brilho,
    primaryColor: primaryColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: brilho,
    ).copyWith(primary: primaryColor, onPrimary: tinta),
    scaffoldBackgroundColor: escuro
        ? const Color(0xFF1F2937)
        : const Color(0xFFF9FAFB),
    fontFamily: 'Roboto',
    appBarTheme: AppBarTheme(
      backgroundColor: escuro ? const Color(0xFF111827) : Colors.white,
      foregroundColor: titulo,
      surfaceTintColor: Colors.transparent,
      elevation: escuro ? 0 : 4,
      scrolledUnderElevation: escuro ? 0 : 4,
      shadowColor: Colors.black26,
      centerTitle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: titulo,
      ),
    ),
    cardTheme: CardThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      margin: EdgeInsets.zero,
      color: escuro ? const Color(0xFF374151) : Colors.white,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withAlpha(60),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: tinta,
        elevation: 0,
        minimumSize: const Size(64, 56),
        textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: titulo,
        minimumSize: const Size(64, 48),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: escuro ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
      border: borda(),
      enabledBorder: borda(),
      focusedBorder: borda(const BorderSide(color: primaryColor, width: 2)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
  );
}
