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
      background: background, surface: surface,
      surfaceAlt: dark ? const Color(0xFF20372D) : const Color(0xFFEAF1EB),
      textStrong: text, textMuted: dark ? const Color(0xFFB3C3B9) : const Color(0xFF69776E),
      accent: dark ? const Color(0xFF8CC9A8) : _green, gold: _gold,
      border: dark ? const Color(0xFF355143) : const Color(0xFFDCE5DD),
      tintA: const Color(0xFFE5F0E8), tintB: const Color(0xFFF5EBD7), tintC: const Color(0xFFE8EDF7),
      heroGreen: dark ? const Color(0xFF173D30) : _green,
    );
    final scheme = ColorScheme.fromSeed(seedColor: _green, brightness: brightness);
    return ThemeData(
      useMaterial3: true, brightness: brightness, colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(backgroundColor: background, foregroundColor: text, elevation: 0),
      cardTheme: CardThemeData(color: surface),
      extensions: [QuraniColorsExtension(colors)],
    );
  }
}
