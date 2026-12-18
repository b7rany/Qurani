import 'package:material_ui/material_ui.dart';

class QuraniColors {
  const QuraniColors({
    required this.background, required this.surface, required this.surfaceAlt,
    required this.textStrong, required this.textMuted, required this.accent,
    required this.gold, required this.border, required this.tintA,
    required this.tintB, required this.tintC, required this.heroGreen,
  });
  final Color background, surface, surfaceAlt, textStrong, textMuted, accent, gold, border, tintA, tintB, tintC, heroGreen;
}

class QuraniColorsExtension extends ThemeExtension<QuraniColorsExtension> {
  const QuraniColorsExtension(this.colors);
  final QuraniColors colors;
  @override
  QuraniColorsExtension copyWith({QuraniColors? colors}) => QuraniColorsExtension(colors ?? this.colors);
  @override
  QuraniColorsExtension lerp(ThemeExtension<QuraniColorsExtension>? other, double t) {
    if (other is! QuraniColorsExtension) return this;
    return t < .5 ? this : other;
  }
}

extension QuraniColorContext on BuildContext {
  QuraniColors get q => Theme.of(this).extension<QuraniColorsExtension>()!.colors;
}
