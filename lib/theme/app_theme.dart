import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const _brandGreen = Color(0xFF146B5B);

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _brandGreen,
      brightness: Brightness.light,
      surface: const Color(0xFFF5F7F5),
    ),
    scaffoldBackgroundColor: const Color(0xFFF5F7F5),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF5F7F5),
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF65C7AF),
      brightness: Brightness.dark,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
  );
}
