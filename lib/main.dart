import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/reading/reading_controller.dart';
import 'core/settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsController.load();
  final reading = await ReadingController.load();
  runApp(QuraniApp(settings: settings, reading: reading));
}
