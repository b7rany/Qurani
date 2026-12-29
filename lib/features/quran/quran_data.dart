import 'dart:convert';

import 'package:flutter/services.dart';

class QuranSurah {
  const QuranSurah({
    required this.number,
    required this.name,
    required this.ayahCount,
    required this.revelationType,
    required this.ayahs,
  });

  final int number;
  final String name;
  final int ayahCount;
  final String revelationType;
  final List<String> ayahs;

  factory QuranSurah.fromJson(Map<String, dynamic> json) {
    return QuranSurah(
      number: json['number'] as int,
      name: json['name'] as String,
      ayahCount: json['ayahCount'] as int,
      revelationType: json['revelationType'] as String,
      ayahs: (json['ayahs'] as List<dynamic>).cast<String>(),
    );
  }
}

class QuranData {
  QuranData._(this.surahs);

  final List<QuranSurah> surahs;

  static Future<QuranData>? _instance;
  static QuranData? _cachedData;

  static QuranData? get cachedData => _cachedData;

  static Future<QuranData> load() {
    return _instance ??= _load();
  }

  static Future<QuranData> _load() async {
    final source = await rootBundle.loadString('assets/quran/quran.json');
    final decoded = jsonDecode(source) as List<dynamic>;
    final surahs = decoded
        .map((item) => QuranSurah.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    if (surahs.length != 114 ||
        surahs.fold<int>(0, (sum, surah) => sum + surah.ayahCount) != 6236) {
      throw const FormatException('Quran data integrity check failed.');
    }

    final data = QuranData._(surahs);
    _cachedData = data;
    return data;
  }
}

class QuranAyahReference {
  const QuranAyahReference({
    required this.surahNumber,
    required this.ayahNumber,
  });

  final int surahNumber;
  final int ayahNumber;

  factory QuranAyahReference.fromJson(List<dynamic> json) {
    if (json.length != 2) {
      throw const FormatException('Invalid Mushaf ayah reference.');
    }
    return QuranAyahReference(
      surahNumber: json[0] as int,
      ayahNumber: json[1] as int,
    );
  }
}

class QuranMushafPage {
  const QuranMushafPage({
    required this.number,
    required this.ayahs,
  });

  final int number;
  final List<QuranAyahReference> ayahs;

  factory QuranMushafPage.fromJson(Map<String, dynamic> json) {
    return QuranMushafPage(
      number: json['page'] as int,
      ayahs: (json['ayahs'] as List<dynamic>)
          .map((item) => QuranAyahReference.fromJson(item as List<dynamic>))
          .toList(growable: false),
    );
  }
}

class QuranPageIndex {
  QuranPageIndex._(this.pages);

  final List<QuranMushafPage> pages;

  static Future<QuranPageIndex>? _instance;
  static QuranPageIndex? _cachedData;

  static QuranPageIndex? get cachedData => _cachedData;

  static Future<QuranPageIndex> load() {
    return _instance ??= _load();
  }

  static Future<QuranPageIndex> _load() async {
    final source = await rootBundle.loadString(
      'assets/mushaf/hafs/page_index.json',
    );
    final decoded = jsonDecode(source) as List<dynamic>;
    final pages = decoded
        .map((item) => QuranMushafPage.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    final totalAyahs = pages.fold<int>(
      0,
      (sum, page) => sum + page.ayahs.length,
    );
    if (pages.length != 604 ||
        totalAyahs != 6236 ||
        pages.asMap().entries.any(
          (entry) => entry.value.number != entry.key + 1 ||
              entry.value.ayahs.isEmpty,
        )) {
      throw const FormatException('Mushaf page index integrity check failed.');
    }

    final index = QuranPageIndex._(pages);
    _cachedData = index;
    return index;
  }

  int pageForAyah(int surahNumber, int ayahNumber) {
    for (final page in pages) {
      if (page.ayahs.any(
        (reference) =>
            reference.surahNumber == surahNumber &&
            reference.ayahNumber == ayahNumber,
      )) {
        return page.number;
      }
    }
    throw RangeError('Ayah $surahNumber:$ayahNumber has no Mushaf page.');
  }

  QuranMushafPage page(int pageNumber) {
    if (pageNumber < 1 || pageNumber > pages.length) {
      throw RangeError.range(pageNumber, 1, pages.length, 'pageNumber');
    }
    return pages[pageNumber - 1];
  }
}
