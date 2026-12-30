import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/features/quran/tafsir_muyassar_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled Tafsir Al-Muyassar covers all 6236 ayahs offline', () async {
    final data = await TafsirMuyassarData.load();

    expect(data.entriesBySurah, hasLength(114));
    expect(data.entriesBySurah[1], hasLength(7));
    expect(data.entriesBySurah[1]!.first.ayahNumber, 1);
    expect(data.entriesBySurah[1]!.first.text, contains('أبتدئ قراءة القرآن'));
    expect(data.entriesBySurah[114], hasLength(6));
    expect(data.entriesBySurah[114]!.last.ayahNumber, 6);
    expect(
      data.entriesBySurah.values.fold<int>(
        0,
        (sum, entries) => sum + entries.length,
      ),
      6236,
    );
  });
}
