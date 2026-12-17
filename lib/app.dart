import 'package:material_ui/material_ui.dart';

import 'features/mushaf/mushaf_screen.dart';

class QuraniApp extends StatelessWidget {
  const QuraniApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF075638);
    return MaterialApp(
      title: 'قرآني',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.light,
      home: const MushafScreen(),
    );
  }
}
