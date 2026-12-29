import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/features/quran/quran_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled Quran data contains 114 surahs and 6236 ayahs', () async {
    final data = await QuranData.load();
    expect(data.surahs, hasLength(114));
    expect(data.surahs.first.name, 'الفاتحة');
    expect(data.surahs.first.ayahCount, 7);
    expect(data.surahs.last.name, 'الناس');
    expect(data.surahs.last.ayahCount, 6);
    expect(
      data.surahs.fold<int>(0, (sum, surah) => sum + surah.ayahCount),
      6236,
    );
  });

  test('bundled page index maps all ayahs to the 604 Mushaf pages', () async {
    final index = await QuranPageIndex.load();
    expect(index.pages, hasLength(604));
    expect(index.page(1).ayahs.first.surahNumber, 1);
    expect(index.page(1).ayahs.first.ayahNumber, 1);
    expect(index.pageForAyah(2, 6), 3);
    expect(index.pageForAyah(114, 6), 604);
    expect(
      index.pages.fold<int>(0, (sum, page) => sum + page.ayahs.length),
      6236,
    );
  });
}
