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
