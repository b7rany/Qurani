import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../notifications/friday_kahf_reminder.dart';

enum QuraniThemeChoice { green, night, system }

const riwayatOptions = <(String, String)>[
  ('حفص عن عاصم', 'hafs'),
];

const editionOptions = <String>[
  'مصحف المدينة — حفص 1405هـ',
];

class SettingsController extends ChangeNotifier {
  SettingsController({
    QuraniThemeChoice themeChoice = QuraniThemeChoice.green,
    double fontScale = 1.0,
    double lineHeight = 1.8,
    String riwayah = 'حفص عن عاصم',
    String edition = 'مصحف المدينة — حفص 1405هـ',
    bool pageMode = false,
    bool fridayKahfReminderEnabled = false,
  }) : _themeChoice = themeChoice,
       _fontScale = fontScale,
       _lineHeight = lineHeight,
       _riwayah = riwayatOptions.any((e) => e.$1 == riwayah) ? riwayah : riwayatOptions.first.$1,
       _edition = editionOptions.contains(edition) ? edition : editionOptions.first,
       _pageMode = pageMode,
       _fridayKahfReminderEnabled = fridayKahfReminderEnabled;

  static const minFontScale = 0.8;
  static const maxFontScale = 1.45;
  static const minLineHeight = 1.4;
  static const maxLineHeight = 2.4;

  QuraniThemeChoice _themeChoice;
  double _fontScale;
  double _lineHeight;
  String _riwayah;
  String _edition;
  bool _pageMode;
  bool _fridayKahfReminderEnabled;

  QuraniThemeChoice get themeChoice => _themeChoice;
  double get fontScale => _fontScale;
  double get lineHeight => _lineHeight;
  String get riwayah => _riwayah;
  String get edition => _edition;
  bool get pageMode => _pageMode;
  bool get fridayKahfReminderEnabled => _fridayKahfReminderEnabled;

  static Future<SettingsController> load() async {
    final p = await SharedPreferences.getInstance();
    // ترحيل الإعدادات السابقة: أي اختيار داكن سابق يتحول إلى الثيم الليلي الأخضر.
    final storedTheme = p.getInt('settings.theme') ?? 1;
    final theme = storedTheme == 4
        ? QuraniThemeChoice.system
        : (storedTheme == 2 || storedTheme == 3)
            ? QuraniThemeChoice.night
            : QuraniThemeChoice.green;
    return SettingsController(
      themeChoice: theme,
      fontScale: p.getDouble('settings.font') ?? 1,
      lineHeight: p.getDouble('settings.line') ?? 1.8,
      riwayah: p.getString('settings.riwayah') ?? riwayatOptions.first.$1,
      edition: p.getString('settings.edition') ?? editionOptions.first,
      pageMode: p.getBool('settings.pageMode') ?? false,
      fridayKahfReminderEnabled: p.getBool('settings.fridayKahfReminder') ?? false,
    );
  }

  void setThemeChoice(QuraniThemeChoice value) {
    _themeChoice = value;
    final storedValue = switch (value) {
      QuraniThemeChoice.green => 1,
      QuraniThemeChoice.night => 2,
      QuraniThemeChoice.system => 4,
    };
    _changed('settings.theme', storedValue);
  }
  void setFontScale(double value) { _fontScale = value.clamp(minFontScale, maxFontScale).toDouble(); _changed('settings.font', _fontScale); }
  void setLineHeight(double value) { _lineHeight = value.clamp(minLineHeight, maxLineHeight).toDouble(); _changed('settings.line', _lineHeight); }
  void setRiwayah(String value) { _riwayah = riwayatOptions.any((e) => e.$1 == value) ? value : riwayatOptions.first.$1; _changed('settings.riwayah', _riwayah); }
  void setEdition(String value) { _edition = editionOptions.contains(value) ? value : editionOptions.first; _changed('settings.edition', _edition); }
  void setPageMode(bool value) { _pageMode = value; _changed('settings.pageMode', value); }

  Future<bool> setFridayKahfReminderEnabled(bool value) async {
    if (value) {
      final scheduled = await FridayKahfReminder.enable();
      if (!scheduled) return false;
    } else {
      await FridayKahfReminder.disable();
    }
    _fridayKahfReminderEnabled = value;
    notifyListeners();
    await _saveValue('settings.fridayKahfReminder', value);
    return true;
  }

  void reset() {
    _themeChoice = QuraniThemeChoice.green;
    _fontScale = 1;
    _lineHeight = 1.8;
    _riwayah = riwayatOptions.first.$1;
    _edition = editionOptions.first;
    _pageMode = false;
    _fridayKahfReminderEnabled = false;
    notifyListeners();
    _saveAll();
    FridayKahfReminder.cancelIfInitialized();
  }

  void _changed(String key, Object value) { notifyListeners(); _saveValue(key, value); }
  Future<void> _saveValue(String key, Object value) async {
    final p = await SharedPreferences.getInstance();
    if (value is int) await p.setInt(key, value);
    if (value is double) await p.setDouble(key, value);
    if (value is String) await p.setString(key, value);
    if (value is bool) await p.setBool(key, value);
  }
  Future<void> _saveAll() async {
    final p = await SharedPreferences.getInstance();
    final storedTheme = switch (_themeChoice) {
      QuraniThemeChoice.green => 1,
      QuraniThemeChoice.night => 2,
      QuraniThemeChoice.system => 4,
    };
    await p.setInt('settings.theme', storedTheme);
    await p.setDouble('settings.font', _fontScale);
    await p.setDouble('settings.line', _lineHeight);
    await p.setString('settings.riwayah', _riwayah);
    await p.setString('settings.edition', _edition);
    await p.setBool('settings.pageMode', _pageMode);
    await p.setBool('settings.fridayKahfReminder', _fridayKahfReminderEnabled);
  }
}

class SettingsScope extends InheritedNotifier<SettingsController> {
  const SettingsScope({super.key, required SettingsController controller, required super.child})
      : super(notifier: controller);
  static SettingsController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'SettingsScope not found');
    return scope!.notifier!;
  }
}
