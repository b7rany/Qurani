import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  static const _green = Color(0xFF07533D);
  static const _gold = Color(0xFFB58A43);

  // تصميم نهاري جديد: عاجي هادئ مع أخضر قرآني واضح.
  static ThemeData light() => _build(
    Brightness.light,
    const Color(0xFFF8F7F1),
    const Color(0xFFFFFFFF),
    const Color(0xFF17251F),
    coffee: false,
  );

  // تصميم ليلي جديد: أخضر عميق ونص فاتح عالي التباين.
  static ThemeData dark() => _build(
    Brightness.dark,
    const Color(0xFF101B17),
    const Color(0xFF192720),
    const Color(0xFFF0F5F1),
    coffee: false,
  );

  // تصميم القهوة: بني محمص وكريمي مع لمسات ذهبية.
  static ThemeData coffee() => _build(
    Brightness.light,
    const Color(0xFFE9DCC8),
    const Color(0xFFFFF8EC),
    const Color(0xFF38251D),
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
    final accent = coffee ? const Color(0xFF704832) : (dark ? const Color(0xFF9BD2B2) : _green);
    final gold = coffee ? const Color(0xFFB58A43) : (dark ? const Color(0xFFE0B86F) : _gold);
    final muted = coffee
        ? const Color(0xFF79634E)
        : (dark ? const Color(0xFFB9C9BF) : const Color(0xFF637168));
    final border = coffee
        ? const Color(0xFFD5C1A5)
        : (dark ? const Color(0xFF456353) : const Color(0xFFDDE5DD));
    final colors = QuraniColors(
      background: background,
      surface: surface,
      surfaceAlt: coffee
          ? const Color(0xFFF1E5D2)
          : (dark ? const Color(0xFF20372D) : const Color(0xFFEEF2EC)),
      textStrong: text,
      textMuted: muted,
      accent: accent,
      gold: gold,
      border: border,
      tintA: coffee ? const Color(0xFFF0E1CA) : (dark ? const Color(0xFF233B30) : const Color(0xFFE5F0E8)),
      tintB: coffee ? const Color(0xFFE7D2B4) : (dark ? const Color(0xFF3A3324) : const Color(0xFFF5EBD7)),
      tintC: coffee ? const Color(0xFFE8DCCB) : (dark ? const Color(0xFF273448) : const Color(0xFFE8EDF7)),
      heroGreen: coffee ? const Color(0xFF5A3B2A) : (dark ? const Color(0xFF173D30) : _green),
    );
    final scheme = ColorScheme.fromSeed(
      seedColor: coffee ? const Color(0xFF704832) : _green,
      brightness: brightness,
    ).copyWith(
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      primary: accent,
      onPrimary: coffee || !dark ? Colors.white : const Color(0xFF092318),
      secondary: gold,
      onSecondary: coffee ? Colors.white : const Color(0xFF2B2112),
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
