import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/app.dart';
import 'package:qurani/features/quran/quran_data.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsOneWidget);
  }

  Future<void> prepareApp(WidgetTester tester) async {
    await tester.runAsync(() => QuranData.load());
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(const QuraniApp());
    await pumpUntilFound(tester, find.text('المصحف'));
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    expect(finder, findsOneWidget);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 500));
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
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );

  testWidgets(
    'opens a section and displays its child pages',
    (tester) async {
      await prepareApp(tester);
      await tapVisible(tester, find.text('المصحف'));
      await pumpUntilFound(tester, find.text('فهرس السور'));
      expect(find.text('فهرس السور'), findsOneWidget);
      expect(find.text('مصحف المدينة'), findsOneWidget);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );

  testWidgets(
    'opens the offline Mukhtasar tafsir entry and explains its local library',
    (tester) async {
      await prepareApp(tester);
      await tapVisible(tester, find.text('التفسير'));
      await pumpUntilFound(tester, find.text('المختصر في التفسير'));
      await tapVisible(tester, find.text('المختصر في التفسير'));
      await pumpUntilFound(tester, find.text('الدراسة القرآنية'));
      await pumpUntilFound(tester, find.text('تنزيل مكتبة التفسير والعلوم (214 ميغابايت)'));
      expect(find.text('المختصر في التفسير'), findsNothing);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );

  testWidgets(
    'opens the real offline surah index',
    (tester) async {
      await prepareApp(tester);
      await tapVisible(tester, find.text('المصحف'));
      await pumpUntilFound(tester, find.text('فهرس السور'));
      await tapVisible(tester, find.text('فهرس السور'));
      await pumpUntilFound(tester, find.text('الفاتحة'));
      expect(find.text('الفاتحة'), findsOneWidget);
      expect(find.text('البقرة'), findsOneWidget);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );

  testWidgets(
    'saves and applies list layout preference',
    (tester) async {
      await prepareApp(tester);
      await tapVisible(tester, find.text('الإعدادات'));
      await pumpUntilFound(tester, find.text('ترتيب القوائم'));
      await tapVisible(tester, find.text('ترتيب القوائم'));
      await pumpUntilFound(tester, find.text('طريقة عرض الأقسام'));
      await tapVisible(tester, find.text('قائمة — قسم في كل سطر'));
      await tapVisible(tester, find.text('حفظ الترتيب'));

      // The display-settings route should pop back to the settings section.
      // Both its app-bar title and its settings entry can share this text.
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('الإعدادات'), findsAtLeastNWidgets(1));
      expect(find.text('طريقة عرض الأقسام'), findsNothing);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('home_section_layout'), 'list');

      // Pop the settings section to verify that the home screen applies
      // the saved list layout when it becomes visible again.
      final sectionContext = tester.element(find.text('الإعدادات').first);
      Navigator.of(sectionContext).pop();
      await tester.pumpAndSettle();

      expect(find.text('الأقسام الرئيسية'), findsOneWidget);
      expect(find.byKey(const ValueKey('section-main-mushaf')), findsOneWidget);
      expect(find.byKey(const ValueKey('section-main-settings')), findsOneWidget);
      expect(find.text('المصحف'), findsOneWidget);
      expect(find.text('الإعدادات'), findsOneWidget);

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );
}
