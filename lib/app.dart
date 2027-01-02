import 'package:material_ui/material_ui.dart';

import 'core/reading/reading_controller.dart';
import 'core/settings/settings_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';

class QuraniApp extends StatelessWidget {
  const QuraniApp({super.key, required this.settings, required this.reading});

  final SettingsController settings;
  final ReadingController reading;

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      controller: settings,
      child: ReadingScope(
        controller: reading,
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) {
            final choice = settings.themeChoice;
            return MaterialApp(
              title: 'قرآني',
              debugShowCheckedModeBanner: false,
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme: AppTheme.green(),
              darkTheme: AppTheme.night(),
              themeMode: switch (choice) {
                QuraniThemeChoice.green => ThemeMode.light,
                QuraniThemeChoice.night => ThemeMode.dark,
                QuraniThemeChoice.system => ThemeMode.system,
              },
              builder: (context, child) {
                final media = MediaQuery.of(context);
                final systemScale = media.textScaler.scale(1.0);
                return Theme(
                  data: Theme.of(context),
                  child: MediaQuery(
                    data: media.copyWith(textScaler: TextScaler.linear(systemScale * settings.fontScale)),
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
              },
              home: const HomeScreen(),
            );
          },
        ),
      ),
    );
  }
}
