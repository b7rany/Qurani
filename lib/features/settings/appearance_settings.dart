import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart';

class AppearanceSettingsScreen extends StatefulWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  State<AppearanceSettingsScreen> createState() =>
      _AppearanceSettingsScreenState();
}

class _AppearanceSettingsScreenState extends State<AppearanceSettingsScreen> {
  ThemeMode _mode = QuraniApp.themeModeNotifier.value;

  String get _value => switch (_mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

  Future<void> _selectMode(ThemeMode mode) async {
    setState(() => _mode = mode);
    QuraniApp.themeModeNotifier.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme_mode', switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('المظهر والخطوط')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('المظهر', style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 8),
          Text(
            'اختر الوضع الذي تريد اختباره. يتغير مظهر المصحف النصي والقوائم فوراً.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Card(
            child: RadioListTile<ThemeMode>(
              value: ThemeMode.light,
              groupValue: _mode,
              onChanged: (value) => _selectMode(value!),
              secondary: const Icon(Icons.light_mode_outlined),
              title: const Text('الوضع النهاري'),
              subtitle: const Text('خلفية فاتحة وألوان القراءة النهارية.'),
            ),
          ),
          Card(
            child: RadioListTile<ThemeMode>(
              value: ThemeMode.dark,
              groupValue: _mode,
              onChanged: (value) => _selectMode(value!),
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('الوضع الليلي'),
              subtitle: const Text('خلفية داكنة ونص واضح للقراءة ليلاً.'),
            ),
          ),
          Card(
            child: RadioListTile<ThemeMode>(
              value: ThemeMode.system,
              groupValue: _mode,
              onChanged: (value) => _selectMode(value!),
              secondary: const Icon(Icons.settings_brightness_outlined),
              title: const Text('حسب إعدادات الجهاز'),
              subtitle: const Text('يتبع الوضع الفاتح أو الداكن في الجهاز.'),
            ),
          ),
          const SizedBox(height: 20),
          Text('معاينة', style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('سُورَةُ الْفَاتِحَةِ',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    )),
                  const SizedBox(height: 12),
                  Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontFamily: 'Amiri',
                      height: 2,
                    ),
                  ),
                  Text(
                    'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ۝',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(height: 2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'اختيار الثيم محفوظ ويُطبّق على التطبيق عند فتحه لاحقاً.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
