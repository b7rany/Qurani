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
}
