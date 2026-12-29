import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/app.dart';
import 'package:qurani/features/quran/quran_data.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> prepareQuranData(WidgetTester tester) async {
    await tester.runAsync(() => QuranData.load());
  }

  Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsOneWidget);
  }

  Future<void> tapSectionItem(WidgetTester tester, String label) async {
    final target = find.text(label);
    await pumpUntilFound(tester, target);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> openQuranSection(WidgetTester tester) async {
    await prepareQuranData(tester);
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const QuraniApp());
    await pumpUntilFound(tester, find.text('المصحف'));
    final homeItem = find.text('المصحف');
    await tester.ensureVisible(homeItem);
    await tester.tap(homeItem);
    await tester.pump(const Duration(milliseconds: 500));
    await pumpUntilFound(tester, find.text('فهرس السور'));
  }

  testWidgets('surah index lists the first and last of 114 surahs', (tester) async {
    await openQuranSection(tester);
    await tapSectionItem(tester, 'فهرس السور');
    await pumpUntilFound(tester, find.text('الفاتحة'));

    expect(find.text('الفاتحة'), findsOneWidget);\n    expect(find.byTooltip('العودة إلى آخر قراءة'), findsOneWidget);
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

    expect(find.text('اختر السورة'), findsOneWidget);\n    expect(find.byTooltip('العودة إلى آخر قراءة'), findsOneWidget);
    expect(find.textContaining('آيات سورة الفاتحة'), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);

    await tester.tap(find.byType(ListTile).first);
    await tester.pump(const Duration(milliseconds: 500));
    await pumpUntilFound(tester, find.text('سورة الفاتحة'));
    expect(find.text('سورة الفاتحة'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('last-read bookmark returns to the saved Mushaf page', (tester) async {\n    SharedPreferences.setMockInitialValues({\n      'quran_last_read_page': 3,\n      'quran_last_read_surah': 2,\n      'quran_last_read_ayah': 6,\n    });\n    await openQuranSection(tester);\n    await tapSectionItem(tester, 'فهرس السور');\n    await tester.tap(find.byTooltip('العودة إلى آخر قراءة'));\n    await tester.pump(const Duration(milliseconds: 500));\n    await pumpUntilFound(tester, find.text('الصفحة ٣ من ٦٠٤'));\n    expect(find.text('الصفحة ٣ من ٦٠٤'), findsOneWidget);\n\n    addTearDown(tester.view.resetPhysicalSize);\n    addTearDown(tester.view.resetDevicePixelRatio);\n  });\n\n  testWidgets('text reading is accessible from the Mushaf section', (tester) async {
    await openQuranSection(tester);
    await tapSectionItem(tester, 'القراءة النصية');
    await pumpUntilFound(tester, find.text('سورة الفاتحة'));

    expect(find.text('سورة الفاتحة'), findsOneWidget);
    expect(find.byTooltip('تكبير الخط'), findsOneWidget);
    expect(find.byTooltip('تصغير الخط'), findsOneWidget);\n    expect(find.byTooltip('حفظ علامة القراءة الحالية'), findsOneWidget);\n    expect(find.text('الصفحة ١ من ٦٠٤'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
