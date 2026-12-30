import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/app.dart';
import 'package:qurani/features/quran/quran_data.dart';
import 'package:qurani/features/quran/quran_index_screens.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> prepareQuranData(WidgetTester tester) async {
    await tester.runAsync(() async {
      await QuranData.load();
      await QuranPageIndex.load();
    });
  }

  Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsOneWidget);
  }

  Future<void> tapSectionChild(WidgetTester tester, String id) async {
    final target = find.byKey(ValueKey('section-child-$id'));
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
    await tapSectionChild(tester, 'surah-index');
    await pumpUntilFound(tester, find.text('الفاتحة'));

    expect(find.text('الفاتحة'), findsOneWidget);
    expect(find.byTooltip('العودة إلى آخر قراءة'), findsOneWidget);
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
    await tapSectionChild(tester, 'ayah-index');
    await pumpUntilFound(tester, find.text('اختر السورة'));

    expect(find.text('اختر السورة'), findsOneWidget);
    expect(find.byTooltip('العودة إلى آخر قراءة'), findsOneWidget);
    expect(find.textContaining('آيات سورة الفاتحة'), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);

    final firstAyah = await tester.runAsync(() async {
      final data = await QuranData.load();
      return data.surahs.first.ayahs.first;
    });
    final firstAyahFinder = find.text(firstAyah!);
    await tester.ensureVisible(firstAyahFinder);
    await tester.tap(firstAyahFinder);
    await tester.pump(const Duration(milliseconds: 500));
    await pumpUntilFound(tester, find.text('سورة الفاتحة'));
    expect(find.text('سورة الفاتحة'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('text reading shows basmala once at eligible surah openings', (tester) async {
    await prepareQuranData(tester);
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;

    const basmala = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';
    for (final surahNumber in [1, 2, 9]) {
      await tester.pumpWidget(
        MaterialApp(
          home: QuranReadingScreen(
            key: ValueKey('quran-reading-$surahNumber'),
            surahNumber: surahNumber,
          ),
        ),
      );
      await pumpUntilFound(tester, find.byKey(const ValueKey('quran-text-pages')));
      await tester.pump(const Duration(milliseconds: 300));

      final renderedText = tester
          .widgetList<RichText>(find.byType(RichText))
          .map((widget) => widget.text.toPlainText())
          .join(' ');
      if (surahNumber == 1 || surahNumber == 2) {
        expect(renderedText.split(basmala).length - 1, 1);
      } else {
        expect(renderedText, isNot(contains(basmala)));
      }
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('last-read bookmark returns to the saved Mushaf page', (tester) async {
    SharedPreferences.setMockInitialValues({
      'quran_last_read_page': 3,
      'quran_last_read_surah': 2,
      'quran_last_read_ayah': 6,
    });
    await openQuranSection(tester);
    await tapSectionChild(tester, 'surah-index');
    await pumpUntilFound(tester, find.byTooltip('العودة إلى آخر قراءة'));
    await tester.tap(find.byTooltip('العودة إلى آخر قراءة'));
    await tester.pump(const Duration(milliseconds: 500));
    await pumpUntilFound(tester, find.text('الصفحة ٣ من ٦٠٤'));
    expect(find.text('الصفحة ٣ من ٦٠٤'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('text reading is accessible from the Mushaf section', (tester) async {
    await openQuranSection(tester);
    await tapSectionChild(tester, 'text-reading');
    await pumpUntilFound(tester, find.byKey(const ValueKey('quran-text-pages')));
    await pumpUntilFound(tester, find.text('سورة الفاتحة'));

    expect(find.text('سورة الفاتحة'), findsOneWidget);
    final firstAyah = await tester.runAsync(() async {
      final data = await QuranData.load();
      return data.surahs.first.ayahs.first;
    });
    expect(find.textContaining(firstAyah!), findsOneWidget);
    expect(find.byTooltip('حفظ علامة القراءة الحالية'), findsOneWidget);
    expect(find.text('الصفحة ١ من ٦٠٤'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
