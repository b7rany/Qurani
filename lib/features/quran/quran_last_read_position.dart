import 'package:shared_preferences/shared_preferences.dart';

class QuranLastReadPosition {
  const QuranLastReadPosition({
    required this.page,
    required this.surahNumber,
    required this.ayahNumber,
  });

  static const String _pageKey = 'quran_last_read_page';
  static const String _surahKey = 'quran_last_read_surah';
  static const String _ayahKey = 'quran_last_read_ayah';

  final int page;
  final int surahNumber;
  final int ayahNumber;

  static Future<QuranLastReadPosition?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final page = preferences.getInt(_pageKey);
    final surah = preferences.getInt(_surahKey);
    final ayah = preferences.getInt(_ayahKey);

    if (page == null || surah == null || ayah == null) {
      return null;
    }
    if (page < 1 || page > 604 ||
        surah < 1 || surah > 114 ||
        ayah < 1) {
      return null;
    }

    return QuranLastReadPosition(
      page: page,
      surahNumber: surah,
      ayahNumber: ayah,
    );
  }

  static Future<void> save({
    required int page,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_pageKey, page);
    await preferences.setInt(_surahKey, surahNumber);
    await preferences.setInt(_ayahKey, ayahNumber);
  }
}
