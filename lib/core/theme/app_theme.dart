import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  static const _green = Color(0xFF07533D);
  static const _gold = Color(0xFFB58A43);

  // الثيم النهاري: أخضر قرآني مع خلفيات كريمية فاتحة.
  static ThemeData green() => _build(
    Brightness.light,
    const Color(0xFFE5F0E8),
    const Color(0xFFF8F5EC),
    const Color(0xFF173D2E),
    night: false,
  );

  // الثيم الليلي: أخضر داكن مع نصوص كريمية ولمسات ذهبية هادئة.
  static ThemeData night() => _build(
    Brightness.dark,
    const Color(0xFF101D17),
    const Color(0xFF1B2A22),
    const Color(0xFFF5EBDD),
    night: true,
  );

  static ThemeData _build(
    Brightness brightness,
    Color background,
    Color surface,
    Color text, {
    required bool night,
  }) {
    final accent = night ? const Color(0xFFA8D5B8) : _green;
    final gold = night ? const Color(0xFFE0BD78) : _gold;
    final muted = night ? const Color(0xFFBACBBF) : const Color(0xFF637168);
    final border = night ? const Color(0xFF3B5144) : const Color(0xFFDDE5DD);
    final colors = QuraniColors(
      background: background,
      surface: surface,
      surfaceAlt: night ? const Color(0xFF24382C) : const Color(0xFFE8F0E8),
      textStrong: text,
      textMuted: muted,
      accent: accent,
      gold: gold,
      border: border,
      tintA: night ? const Color(0xFF263D30) : const Color(0xFFE5F0E8),
      tintB: night ? const Color(0xFF3A3527) : const Color(0xFFF5EBD7),
      tintC: night ? const Color(0xFF293747) : const Color(0xFFE8EDF7),
      heroGreen: night ? const Color(0xFF123D2D) : _green,
    );
    final scheme = ColorScheme.fromSeed(
      seedColor: _green,
      brightness: brightness,
    ).copyWith(
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      primary: accent,
      onPrimary: night ? const Color(0xFF102218) : Colors.white,
      secondary: gold,
      onSecondary: const Color(0xFF2B2112),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        titleTextStyle: TextStyle(color: text, fontSize: 20, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(color: surface),
      listTileTheme: ListTileThemeData(
        textColor: text,
        iconColor: accent,
        subtitleTextStyle: TextStyle(color: muted),
      ),
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        bodyColor: text,
        displayColor: text,
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: night ? const Color(0xFF263D30) : const Color(0xFF174B38),
        contentTextStyle: TextStyle(color: night ? const Color(0xFFF5EBDD) : Colors.white),
        actionTextColor: night ? const Color(0xFFE0BD78) : const Color(0xFFD8EBDD),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: border,
        circularTrackColor: border,
      ),
      iconTheme: IconThemeData(color: accent),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: TextStyle(color: muted),
        hintStyle: TextStyle(color: muted),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: border),
          borderRadius: BorderRadius.circular(14),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: accent, width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      extensions: [QuraniColorsExtension(colors)],
    );
  }
}
