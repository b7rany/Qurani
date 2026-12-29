import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/app.dart';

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
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(const QuraniApp());
    await pumpUntilFound(tester, find.text('المصحف'));
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    const keys = <String, String>{
      'المصحف': 'section-main-mushaf',
      'الإعدادات': 'section-main-settings',
      'فهرس السور': 'section-child-surah-index',
      'ترتيب القوائم': 'section-child-display-order',
    };
    final label = finder.evaluate().isEmpty ? '' : (finder.evaluate().first.widget as Text).data ?? '';
    final target = keys.containsKey(label) ? find.byKey(ValueKey(keys[label])) : finder;
    if (target.evaluate().isEmpty) {
      final visibleTexts = tester.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? w.textSpan?.toPlainText() ?? '').where((v) => v.isNotEmpty).toList();
      debugDumpApp();
      // ignore: avoid_print
      print('HOME_NAV_DIAGNOSTIC label=$label texts=$visibleTexts inkWells=' + find.byType(InkWell).evaluate().length.toString() + ' listTiles=' + find.byType(ListTile).evaluate().length.toString());
    }
    expect(target, findsOneWidget);
    await tester.ensureVisible(target);
    await tester.tap(target);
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
    'opens the real offline surah index',
    (tester) async {
      await prepareApp(tester);
      await tapVisible(tester, find.text('المصحف'));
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
      await tapVisible(tester, find.text('ترتيب القوائم'));
      await tapVisible(tester, find.text('قائمة — قسم في كل سطر'));
      await tapVisible(tester, find.text('حفظ الترتيب'));

      expect(find.text('ترتيب القوائم'), findsOneWidget);
      final settingsContext = tester.element(find.text('ترتيب القوائم'));
      Navigator.of(settingsContext).pop();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('محتوى قرآني وأدوات دراسة تعمل دون اتصال.'), findsOneWidget);
      expect(find.text('الأقسام الرئيسية'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('home_section_layout'), 'list');
      expect(find.byTooltip('إعدادات ترتيب الأقسام'), findsNothing);

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );
}
