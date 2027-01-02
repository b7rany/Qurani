import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/app.dart';
import 'package:qurani/core/quran/quran_metadata.dart';
import 'package:qurani/core/quran/quran_source.dart';
import 'package:qurani/core/reading/reading_controller.dart';
import 'package:qurani/core/settings/settings_controller.dart';
import 'package:qurani/features/reader/quran_text_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Qurani opens the Arabic home screen with RTL navigation', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(QuraniApp(settings: SettingsController(), reading: ReadingController()));
    expect(find.text('قرآني'), findsOneWidget);
    expect(find.text('القرآن الكريم وعلومه'), findsOneWidget);
    expect(find.text('آخر موضع قراءة'), findsOneWidget);
    expect(find.text('التفسير'), findsOneWidget);
    expect(find.text('علوم القرآن'), findsOneWidget);
    expect(find.text('المؤشرات والفهارس'), findsOneWidget);
    expect(find.text('البحث القرآني'), findsOneWidget);
    expect(find.text('الحفظ والمحفوظات'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('القرآن'), findsOneWidget);
    expect(find.text('التقدم'), findsOneWidget);
    expect(find.text('المحفوظات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsNWidgets(2));
    expect(find.text('الأحاديث النبوية'), findsNothing);
    expect(find.text('صحيح البخاري'), findsNothing);
    expect(find.text('صحيح مسلم'), findsNothing);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Qurani opens the mushaf from the Arabic Quran tab', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(QuraniApp(settings: SettingsController(), reading: ReadingController()));
    await tester.tap(find.text('القرآن'));
    await tester.pumpAndSettle();
    expect(find.text('المصحف الشريف'), findsOneWidget);
    expect(find.text('حفص عن عاصم').first, findsOneWidget);
    expect(find.text('شكل الطبعة'), findsOneWidget);
    expect(find.text('مصحف المدينة — حفص 1405هـ'), findsNWidgets(2));
    expect(find.text('مصحف التجويد'), findsNothing);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });


  testWidgets('Quran text page scales to fit the phone viewport without vertical scrolling', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    final settings = SettingsController();
    settings.setPageMode(false);
    settings.setFontScale(1.8);
    final reading = ReadingController(source: _FakeSource());
    await tester.pumpWidget(QuraniApp(settings: settings, reading: reading));
    await tester.tap(find.text('القرآن'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('فتح المصحف'), 260);
    await tester.ensureVisible(find.text('فتح المصحف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فتح المصحف'));
    await tester.pumpAndSettle();

    final page = find.byType(QuranTextPage);
    expect(page, findsWidgets);
    expect(find.descendant(of: page.first, matching: find.byWidgetPredicate((widget) => widget is FittedBox && widget.alignment == Alignment.topCenter)), findsOneWidget);
    expect(find.descendant(of: page.first, matching: find.byType(SingleChildScrollView)), findsNothing);
    expect(tester.takeException(), isNull);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  test('settings controller updates values, clamps and resets', () {
    final settings = SettingsController();
    var notified = 0;
    settings.addListener(() => notified++);

    settings.setThemeChoice(QuraniThemeChoice.night);
    expect(settings.themeChoice, QuraniThemeChoice.night);

    settings.setFontScale(5);
    expect(settings.fontScale, SettingsController.maxFontScale);

    settings.setRiwayah('رواية غير موجودة');
    expect(settings.riwayah, riwayatOptions.first.$1);

    final changes = notified;
    settings.reset();
    expect(settings.themeChoice, QuraniThemeChoice.green);
    expect(settings.fontScale, 1.0);
    expect(notified, changes + 1);
  });

  testWidgets('settings tab switches the app to the green night theme', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    final settings = SettingsController();
    await tester.pumpWidget(QuraniApp(settings: settings, reading: ReadingController()));
    await tester.tap(find.text('الإعدادات').last);
    await tester.pumpAndSettle();
    expect(find.text('المظهر'), findsOneWidget);

    await tester.tap(find.text('ليلي'));
    await tester.pumpAndSettle();
    expect(settings.themeChoice, QuraniThemeChoice.night);
    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  test('reading controller keeps position, bookmarks and memorized verses', () {
    final reading = ReadingController();
    expect(reading.lastPosition, isNull);

    reading.setLastPosition(const ReadingPosition(sura: 2, aya: 5, page: 3));
    expect(reading.lastPosition?.page, 3);

    reading.setLastPosition(const ReadingPosition(sura: 999, aya: 1));
    expect(reading.lastPosition?.sura, 2);

    reading.toggleBookmark(2, 5, page: 3);
    expect(reading.isBookmarked(2, 5), isTrue);
    expect(reading.bookmarks, hasLength(1));
    reading.toggleBookmark(2, 5);
    expect(reading.bookmarks, isEmpty);

    reading.toggleBookmark(0, 1);
    expect(reading.bookmarks, isEmpty);

    reading.toggleMemorized(2, 5, page: 3);
    expect(reading.isMemorized(2, 5), isTrue);
    expect(reading.memorized, hasLength(1));
    reading.removeMemorized(const ReadingBookmark(sura: 2, aya: 5, page: 3));
    expect(reading.isMemorized(2, 5), isFalse);
    expect(reading.memorized, isEmpty);
  });

  testWidgets('memorization destination lists and removes saved verses', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    final reading = ReadingController();
    reading.toggleMemorized(1, 1, page: 1);
    await tester.pumpWidget(QuraniApp(settings: SettingsController(), reading: reading));
    await tester.tap(find.byTooltip('القائمة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الحفظ والختمات'));
    await tester.pumpAndSettle();
    expect(find.text('الحفظ والمراجعة'), findsOneWidget);
    expect(find.text('السورة ١ · الآية ١'), findsOneWidget);
    await tester.tap(find.byTooltip('إزالة من آيات الحفظ'));
    await tester.pumpAndSettle();
    expect(find.text('سجّل الآيات للحفظ بالنقر مرتين على رقم الآية أثناء القراءة، وستظهر هنا لمتابعتها.'), findsOneWidget);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('reader shows an honest empty state without a verified source', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    final settings = SettingsController()..setPageMode(false);
    await tester.pumpWidget(QuraniApp(
      settings: settings,
      reading: ReadingController(source: UnconfiguredQuranSource()),
    ));
    await tester.tap(find.text('القرآن'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('فتح المصحف'), 300);
    await tester.ensureVisible(find.text('فتح المصحف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فتح المصحف'));
    await tester.pumpAndSettle();
    expect(find.text('نزّل ملف الرواية أولاً'), findsOneWidget);
    expect(find.text('فتح مكتبة التنزيل'), findsOneWidget);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('reader saves position and bookmarks from a source', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    final reading = ReadingController(source: _FakeSource());
    final settings = SettingsController()..setPageMode(false);
    await tester.pumpWidget(QuraniApp(settings: settings, reading: reading));
    await tester.tap(find.text('القرآن'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('فتح المصحف'), 300);
    await tester.ensureVisible(find.text('فتح المصحف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فتح المصحف'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('ayah-marker-1-1')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(reading.lastPosition?.aya, 1);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  testWidgets('reader bookmarks a verse by long-pressing its marker', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    final reading = ReadingController(source: _FakeSource());
    final settings = SettingsController()..setPageMode(false);
    await tester.pumpWidget(QuraniApp(settings: settings, reading: reading));
    await tester.tap(find.text('القرآن'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('فتح المصحف'), 300);
    await tester.ensureVisible(find.text('فتح المصحف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فتح المصحف'));
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(const ValueKey('ayah-marker-1-2')));
    await tester.pump();
    expect(reading.isBookmarked(1, 2), isTrue);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Quran sciences index opens from the drawer and lists core topics', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(QuraniApp(settings: SettingsController(), reading: ReadingController()));
    await tester.tap(find.byTooltip('القائمة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('علوم القرآن الكريم'));
    await tester.pumpAndSettle();
    expect(find.text('موسوعة علوم القرآن'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('مدخل إلى علوم القرآن'), 250);
    expect(find.text('مدخل إلى علوم القرآن'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('جمع القرآن وكتابته'), 250);
    expect(find.text('جمع القرآن وكتابته'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('الوقف والابتداء'), 350);
    expect(find.text('الوقف والابتداء'), findsOneWidget);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  test('Quran metadata covers all 114 surahs, 6236 ayahs, and 30 juzs', () {
    expect(quranSurahs.length, 114);
    expect(quranJuzs.length, 30);
    final totalAyahs = quranSurahs.fold<int>(0, (sum, s) => sum + s.ayahCount);
    expect(totalAyahs, 6236);
    expect(quranSurahs.first.name, 'الفاتحة');
    expect(quranSurahs.last.name, 'الناس');
    expect(quranTopics, isNotEmpty);
  });

  test('ReadingController persists khatmahs, daily goal, and notes', () async {
    final controller = await ReadingController.load();
    expect(controller.completedKhatmahs, 0);
    expect(controller.dailyPagesGoal, 20);

    controller.setDailyPagesGoal(10);
    controller.incrementKhatmah();
    controller.addNote(sura: 2, aya: 255, page: 42, text: 'آية الكرسي أعظم آية');
    await Future<void>.delayed(Duration.zero);

    final reloaded = await ReadingController.load();
    expect(reloaded.completedKhatmahs, 1);
    expect(reloaded.dailyPagesGoal, 10);
    expect(reloaded.notes.length, 1);
    expect(reloaded.notes.first.sura, 2);
    expect(reloaded.notes.first.aya, 255);
    expect(reloaded.notes.first.text, 'آية الكرسي أعظم آية');

    reloaded.removeNote(reloaded.notes.first.id);
    expect(reloaded.notes, isEmpty);
  });

  testWidgets('Quran index opens from Mushaf tab and filters surahs, juzs, and topics', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(QuraniApp(settings: SettingsController(), reading: ReadingController()));
    await tester.tap(find.text('القرآن'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('فهرس السور والأجزاء والموضوعات'), 260);
    await tester.tap(find.text('فهرس السور والأجزاء والموضوعات'));
    await tester.pumpAndSettle();

    expect(find.text('فهرس القرآن الكريم'), findsOneWidget);
    expect(find.text('سورة الفاتحة'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'الكهف');
    await tester.pumpAndSettle();
    expect(find.text('سورة الكهف'), findsOneWidget);

    await tester.tap(find.text('الأجزاء'));
    await tester.pumpAndSettle();
    expect(find.text('الجزء الأول'), findsOneWidget);

    await tester.tap(find.text('الموضوعات'));
    await tester.pumpAndSettle();
    expect(find.text('التوحيد والعقيدة'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Progress tab shows khatmah tracker and saves personal notes', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    final reading = ReadingController();
    await tester.pumpWidget(QuraniApp(settings: SettingsController(), reading: reading));
    await tester.tap(find.text('التقدم'));
    await tester.pumpAndSettle();

    expect(find.text('متابعة الختمة'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('تسجيل إتمام ختمة'), 200);
    await tester.tap(find.text('تسجيل إتمام ختمة'));
    await tester.pumpAndSettle();
    expect(reading.completedKhatmahs, 1);

    await tester.scrollUntilVisible(find.text('الملاحظات والفوائد'), 200);
    expect(find.text('الملاحظات والفوائد'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('إضافة'), 200);
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'فائدة تدبرية');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(reading.notes.length, 1);
    expect(find.text('فائدة تدبرية'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Tajweed screen opens from Quran sciences and displays Hafs rules', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(QuraniApp(settings: SettingsController(), reading: ReadingController()));
    await tester.tap(find.text('علوم القرآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أحكام التجويد وعلامات الوقف'));
    await tester.pumpAndSettle();

    expect(find.text('التجويد برواية حفص عن عاصم'), findsOneWidget);
    expect(find.text('أحكام النون الساكنة والتنوين'), findsOneWidget);
    expect(find.text('الإظهار الحلقي'), findsOneWidget);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Gharib al-Quran screen opens from Quran sciences and filters words', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(QuraniApp(settings: SettingsController(), reading: ReadingController()));
    await tester.tap(find.text('علوم القرآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('معاني الكلمات وغريب القرآن'));
    await tester.pumpAndSettle();

    expect(find.text('غريب القرآن ومعاني الكلمات'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'الصمد');
    await tester.pumpAndSettle();
    expect(find.text('الصَّمَدُ'), findsOneWidget);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

}

class _FakeSource extends QuranSource {
  @override
  Future<List<AyahRecord>> loadPage({
    required String riwayah,
    required String edition,
    required int page,
  }) async {
    return const [
      AyahRecord(sura: 1, aya: 1, text: 'اختبار أول'),
      AyahRecord(sura: 1, aya: 2, text: 'اختبار ثان'),
    ];
  }
}
