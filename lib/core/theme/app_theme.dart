import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  static const _green = Color(0xFF07533D);
  static const _gold = Color(0xFFB58A43);

  // التصميم الأخضر القرآني: الاختيار الافتراضي والنهاري.
  static ThemeData green() => _build(
    Brightness.light,
    const Color(0xFFE5F0E8),
    const Color(0xFFF2F7F2),
    const Color(0xFF173D2E),
    coffee: false,
  );

  // تصميم بني القهوة الليلي: خلفيات بنية داكنة ونصوص كريمية واضحة.
  static ThemeData coffee() => _build(
    Brightness.dark,
    const Color(0xFF1B140F),
    const Color(0xFF2A1E17),
    const Color(0xFFF5EBDD),
    coffee: true,
  );

  static ThemeData _build(
    Brightness brightness,
    Color background,
    Color surface,
    Color text, {
    required bool coffee,
  }) {
    final dark = brightness == Brightness.dark;
    final accent = coffee ? const Color(0xFFD2A66B) : (dark ? const Color(0xFF9BD2B2) : _green);
    final gold = coffee ? const Color(0xFFB58A43) : (dark ? const Color(0xFFE0B86F) : _gold);
    final muted = coffee
        ? const Color(0xFFD0BDA8)
        : (dark ? const Color(0xFFB9C9BF) : const Color(0xFF637168));
    final border = coffee
        ? const Color(0xFF594236)
        : (dark ? const Color(0xFF456353) : const Color(0xFFDDE5DD));
    final colors = QuraniColors(
      background: background,
      surface: surface,
      surfaceAlt: coffee
          ? const Color(0xFF38291F)
          : (dark ? const Color(0xFF20372D) : const Color(0xFFDCEADF)),
      textStrong: text,
      textMuted: muted,
      accent: accent,
      gold: gold,
      border: border,
      tintA: coffee ? const Color(0xFF3B2B20) : (dark ? const Color(0xFF233B30) : const Color(0xFFE5F0E8)),
      tintB: coffee ? const Color(0xFF463326) : (dark ? const Color(0xFF3A3324) : const Color(0xFFF5EBD7)),
      tintC: coffee ? const Color(0xFF302720) : (dark ? const Color(0xFF273448) : const Color(0xFFE8EDF7)),
      heroGreen: coffee ? const Color(0xFF493021) : (dark ? const Color(0xFF173D30) : _green),
    );
    final scheme = ColorScheme.fromSeed(
      seedColor: coffee ? const Color(0xFF9B6B45) : _green,
      brightness: brightness,
    ).copyWith(
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      primary: accent,
      onPrimary: coffee ? const Color(0xFF24170F) : Colors.white,
      secondary: gold,
      onSecondary: coffee ? const Color(0xFF24170F) : const Color(0xFF2B2112),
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
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: coffee ? const Color(0xFF493326) : const Color(0xFF174B38),
        contentTextStyle: TextStyle(color: coffee ? const Color(0xFFFFF4E6) : Colors.white),
        actionTextColor: coffee ? const Color(0xFFE8C58F) : const Color(0xFFD8EBDD),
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
