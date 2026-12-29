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
    if (finder.evaluate().isEmpty) {
      final visibleTexts = tester.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? w.textSpan?.toPlainText() ?? '').where((v) => v.isNotEmpty).toList();
      debugDumpApp();
      // ignore: avoid_print
      print('QURAN_INDEX_DIAGNOSTIC texts=$visibleTexts loading=' + find.byType(CircularProgressIndicator).evaluate().length.toString() + ' errors=' + find.textContaining('تعذر تحميل بيانات القرآن').evaluate().length.toString());
    }
    expect(finder, findsOneWidget);
  }

  Future<void> tapSectionItem(WidgetTester tester, String label) async {
    const childIds = <String, String>{
      'القراءة النصية': 'text-reading',
      'مصحف المدينة': 'madinah-mushaf',
      'فهرس السور': 'surah-index',
      'فهرس الآيات': 'ayah-index',
    };
    final target = find.byKey(ValueKey('section-child-${childIds[label]}'));
    await pumpUntilFound(tester, target);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> openQuranSection(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const QuraniApp());
    await pumpUntilFound(tester, find.text('المصحف'));
    final homeItem = find.byKey(const ValueKey('section-main-mushaf'));
    await tester.ensureVisible(homeItem);
    await tester.tap(homeItem);
    await tester.pump(const Duration(milliseconds: 500));
    await pumpUntilFound(tester, find.text('فهرس السور'));
  }

  testWidgets('surah index lists the first and last of 114 surahs', (tester) async {
    await openQuranSection(tester);
    await tapSectionItem(tester, 'فهرس السور');
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('تعذر تحميل بيانات القرآن'), findsNothing);
    await pumpUntilFound(tester, find.text('الفاتحة'));

    expect(find.text('الفاتحة'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('الناس'),
      500,
      scrollable: find.descendant(
        of: find.byType(Scaffold).last,
        matching: find.byType(Scrollable),
      ).last,
    );
    expect(find.text('الناس'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('ayah index displays verses and opens selected ayah', (tester) async {
    await openQuranSection(tester);
    await tapSectionItem(tester, 'فهرس الآيات');
    await pumpUntilFound(tester, find.text('اختر السورة'));

    expect(find.text('اختر السورة'), findsOneWidget);
    expect(find.textContaining('آيات سورة الفاتحة'), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);

    await tester.tap(find.byType(ListTile).first);
    await tester.pump(const Duration(milliseconds: 500));
    await pumpUntilFound(tester, find.text('سورة الفاتحة'));
    expect(find.text('سورة الفاتحة'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('text reading is accessible from the Mushaf section', (tester) async {
    await openQuranSection(tester);
    await tapSectionItem(tester, 'القراءة النصية');
    await pumpUntilFound(tester, find.text('سورة الفاتحة'));

    expect(find.text('سورة الفاتحة'), findsOneWidget);
    expect(find.byTooltip('تكبير الخط'), findsOneWidget);
    expect(find.byTooltip('تصغير الخط'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
