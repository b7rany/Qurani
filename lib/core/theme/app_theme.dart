import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  static const _green = Color(0xFF07533D);
  static const _gold = Color(0xFFB58A43);

  static ThemeData light() => _build(Brightness.light, const Color(0xFFF7F8F5), const Color(0xFFFFFFFF), const Color(0xFF17251F));
  static ThemeData paper() => _build(Brightness.light, const Color(0xFFF3EBD8), const Color(0xFFFFF9EC), const Color(0xFF302719));
  static ThemeData dark() => _build(Brightness.dark, const Color(0xFF101B17), const Color(0xFF192720), const Color(0xFFEAF1EC));

  static ThemeData _build(Brightness brightness, Color background, Color surface, Color text) {
    final dark = brightness == Brightness.dark;
    final colors = QuraniColors(
      background: background,
      surface: surface,
      surfaceAlt: dark ? const Color(0xFF20372D) : const Color(0xFFEAF1EB),
      textStrong: text,
      textMuted: dark ? const Color(0xFFB3C3B9) : const Color(0xFF69776E),
      accent: dark ? const Color(0xFF8CC9A8) : _green,
      gold: dark ? const Color(0xFFE0B86F) : _gold,
      border: dark ? const Color(0xFF456353) : const Color(0xFFDCE5DD),
      tintA: dark ? const Color(0xFF233B30) : const Color(0xFFE5F0E8),
      tintB: dark ? const Color(0xFF3A3324) : const Color(0xFFF5EBD7),
      tintC: dark ? const Color(0xFF273448) : const Color(0xFFE8EDF7),
      heroGreen: dark ? const Color(0xFF173D30) : _green,
    );
    final scheme = ColorScheme.fromSeed(seedColor: _green, brightness: brightness).copyWith(
      surface: surface,
      onSurface: text,
      onSurfaceVariant: dark ? const Color(0xFFC3D0C8) : const Color(0xFF58665E),
      primary: dark ? const Color(0xFF8CC9A8) : _green,
      onPrimary: dark ? const Color(0xFF092318) : Colors.white,
      secondary: dark ? const Color(0xFFE0B86F) : _gold,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      appBarTheme: AppBarTheme(backgroundColor: background, foregroundColor: text, elevation: 0),
      cardTheme: CardThemeData(color: surface),
      listTileTheme: ListTileThemeData(
        textColor: text,
        iconColor: dark ? const Color(0xFF8CC9A8) : _green,
        subtitleTextStyle: TextStyle(color: dark ? const Color(0xFFB3C3B9) : const Color(0xFF69776E)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: TextStyle(color: dark ? const Color(0xFFB3C3B9) : const Color(0xFF69776E)),
        hintStyle: TextStyle(color: dark ? const Color(0xFF9FB2A6) : const Color(0xFF7B877F)),
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: colors.border), borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: colors.accent, width: 1.5), borderRadius: BorderRadius.circular(14)),
      ),
      extensions: [QuraniColorsExtension(colors)],
    );
  }
}
