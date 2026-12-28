import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> prepareApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const QuraniApp());
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(
    WidgetTester tester,
    Finder finder,
  ) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows the Arabic Qurani home screen with three-column sections',
    (tester) async {
      await prepareApp(tester);

      expect(find.text('قرآني'), findsOneWidget);
      expect(find.text('الأقسام الرئيسية'), findsOneWidget);
      expect(find.text('المصحف'), findsOneWidget);
      expect(find.text('التفسير'), findsOneWidget);
      expect(find.text('علوم القرآن'), findsOneWidget);
    },
  );

  testWidgets(
    'opens a section and displays its child pages',
    (tester) async {
      await prepareApp(tester);

      await tapVisible(tester, find.text('المصحف'));

      expect(find.text('فهرس السور'), findsOneWidget);
      expect(find.text('مصحف المدينة'), findsOneWidget);
    },
  );

  testWidgets(
    'opens a content leaf with source verification notice',
    (tester) async {
      await prepareApp(tester);

      await tapVisible(tester, find.text('المصحف'));
      await tapVisible(tester, find.text('فهرس السور'));

      expect(
        find.text('هذا الفرع ضمن نطاق التطبيق.'),
        findsOneWidget,
      );

      expect(
        find.textContaining(
          'لن نعرض نصوصاً قرآنية أو تفاسير تجريبية.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'saves and applies list layout preference',
    (tester) async {
      await prepareApp(tester);

      await tapVisible(tester, find.text('الإعدادات'));

      await tapVisible(tester, find.text('ترتيب القوائم'));

      await tapVisible(
        tester,
        find.text('قائمة — قسم في كل سطر'),
      );

      await tapVisible(tester, find.text('حفظ الترتيب'));

      expect(
        find.text('محتوى قرآني وأدوات دراسة تعمل دون اتصال.'),
        findsOneWidget,
      );

      expect(
        find.text('الأقسام الرئيسية'),
        findsOneWidget,
      );

      expect(
        find.byTooltip('إعدادات ترتيب الأقسام'),
        findsNothing,
      );

      final prefs = await SharedPreferences.getInstance();

      expect(
        prefs.getString('home_section_layout'),
        'list',
      );
    },
  );

  tearDown(() {
    // Reset is handled by the test binding.
  });
}
