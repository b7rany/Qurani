
import 'dart:ui';

import 'package:flutter/material.dart';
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
    expect(finder, findsOneWidget);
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

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );

  testWidgets(
    'opens a section and displays its child pages',
    (tester) async {
      await prepareApp(tester);

      await tapVisible(tester, find.text('المصحف'));

      expect(find.text('فهرس السور'), findsOneWidget);
      expect(find.text('مصحف المدينة'), findsOneWidget);

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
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

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );

  testWidgets(
    'saves and applies list layout preference',
    (tester) async {
      await prepareApp(tester);

      // فتح قسم الإعدادات.
      await tapVisible(tester, find.text('الإعدادات'));

      // فتح إعدادات ترتيب القوائم.
      await tapVisible(tester, find.text('ترتيب القوائم'));

      // اختيار عرض القائمة.
      await tapVisible(
        tester,
        find.text('قائمة — قسم في كل سطر'),
      );

      // حفظ الاختيار والعودة إلى شاشة الإعدادات.
      await tapVisible(tester, find.text('حفظ الترتيب'));

      expect(
        find.text('ترتيب القوائم'),
        findsOneWidget,
      );

      // العودة إلى الشاشة الرئيسية باستخدام Navigator.
      final settingsContext = tester.element(
        find.text('ترتيب القوائم'),
      );

      Navigator.of(settingsContext).pop();
      await tester.pumpAndSettle();

      // التحقق من ظهور الشاشة الرئيسية.
      expect(
        find.text('محتوى قرآني وأدوات دراسة تعمل دون اتصال.'),
        findsOneWidget,
      );

      expect(
        find.text('الأقسام الرئيسية'),
        findsOneWidget,
      );

      // التحقق من حفظ التفضيل.
      final prefs = await SharedPreferences.getInstance();

      expect(
        prefs.getString('home_section_layout'),
        'list',
      );

      // التأكد من عدم ظهور زر ترتيب الأقسام القديم.
      expect(
        find.byTooltip('إعدادات ترتيب الأقسام'),
        findsNothing,
      );

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    },
  );
}
