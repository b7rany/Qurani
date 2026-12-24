import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/notifications/friday_kahf_reminder.dart';
import 'core/quran/kfgqpc_quran_source.dart';
import 'core/quran/mushaf_store.dart';
import 'core/reading/reading_controller.dart';
import 'core/settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FridayKahfReminder.initialize();
  final settings = await SettingsController.load();
  await MushafStore.restoreSelection();
  // مزامنة اختيار الطبعة المحفوظ مع قائمة الإعدادات الموحدة.
  settings.setEdition(MushafStore.current.name);
  if (settings.fridayKahfReminderEnabled) {
    await FridayKahfReminder.enable();
  }
  final reading = await ReadingController.load(source: KfgqpcQuranSource());
  runApp(QuraniApp(settings: settings, reading: reading));
}
