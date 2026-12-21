import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class QuranReciter {
  const QuranReciter({required this.code, required this.name, required this.nameLatin, required this.recitationCount});
  final String code;
  final String name;
  final String nameLatin;
  final int recitationCount;

  factory QuranReciter.fromJson(Map<String, dynamic> json) => QuranReciter(
    code: (json['code'] ?? '').toString(),
    name: (json['name'] ?? json['name_latin'] ?? '').toString(),
    nameLatin: (json['name_latin'] ?? '').toString(),
    recitationCount: int.tryParse((json['recitation_count'] ?? 0).toString()) ?? 0,
  );
}

class QuranRecitation {
  const QuranRecitation({required this.code, required this.style, required this.riwayah, required this.surahs});
  final String code;
  final String style;
  final String riwayah;
  final List<int> surahs;

  factory QuranRecitation.fromJson(Map<String, dynamic> json) {
    final riwayahs = (json['riwayahs'] as List? ?? const []);
    final first = riwayahs.isNotEmpty && riwayahs.first is Map ? riwayahs.first as Map : const {};
    final coverage = json['coverage'] is Map ? json['coverage'] as Map : const {};
    return QuranRecitation(
      code: (json['code'] ?? '').toString(),
      style: (json['style'] ?? 'murattal').toString(),
      riwayah: (first['code'] ?? '').toString(),
      surahs: (coverage['surahs'] as List? ?? const []).map((e) => int.tryParse(e.toString()) ?? 0).where((e) => e >= 1 && e <= 114).toList(),
    );
  }
}

class Mp3QuranApi {
  Mp3QuranApi._();
  static const _host = 'api.mp3quran.net';

  static Future<List<QuranReciter>> reciters({String query = ''}) async {
    final uri = Uri.https(_host, '/v4/reciters', {
      'all': 'true',
      'locale': 'ar',
      if (query.trim().isNotEmpty) 'q': query.trim(),
    });
    final prefs = await SharedPreferences.getInstance();
    try {
      final json = await _get(uri);
      final rows = (json['data'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => QuranReciter.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.code.isNotEmpty && e.name.isNotEmpty)
          .toList();
      rows.sort((a, b) => a.name.compareTo(b.name));
      await prefs.setString('audio.reciters', jsonEncode(rows.map((e) => {
        'code': e.code, 'name': e.name, 'name_latin': e.nameLatin,
        'recitation_count': e.recitationCount,
      }).toList()));
      return rows;
    } catch (_) {
      final cached = prefs.getString('audio.reciters');
      if (cached == null) rethrow;
      final decoded = jsonDecode(cached);
      if (decoded is! List) rethrow;
      return decoded.whereType<Map>()
          .map((e) => QuranReciter.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
  }

  static Future<List<QuranRecitation>> recitations(String reciterCode) async {
    final uri = Uri.https(_host, '/v4/recitations', {
      'reciter': reciterCode,
      'all': 'true',
      'locale': 'ar',
    });
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'audio.recitations.${Uri.encodeComponent(reciterCode)}';
    try {
      final json = await _get(uri);
      final rows = (json['data'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => QuranRecitation.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.code.isNotEmpty)
          .toList();
      await prefs.setString(cacheKey, jsonEncode(rows.map((e) => {
        'code': e.code, 'style': e.style, 'riwayahs': [{'code': e.riwayah}],
        'coverage': {'surahs': e.surahs},
      }).toList()));
      return rows;
    } catch (_) {
      final cached = prefs.getString(cacheKey);
      if (cached == null) rethrow;
      final decoded = jsonDecode(cached);
      if (decoded is! List) rethrow;
      return decoded.whereType<Map>()
          .map((e) => QuranRecitation.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
  }

  static Future<String> surahAudioUrl(String recitationCode, int surah) async {
    final uri = Uri.https(_host, '/v4/recitations/$recitationCode/surahs/$surah');
    final json = await _get(uri);
    final data = json['data'] is Map ? json['data'] as Map : const {};
    final files = data['files'] is Map ? data['files'] as Map : const {};
    final original = files['original'] is Map ? files['original'] as Map : const {};
    final url = (original['url'] ?? '').toString();
    final parsed = Uri.tryParse(url);
    if (parsed == null || !parsed.hasScheme || (parsed.scheme != 'https' && parsed.scheme != 'http')) {
      throw const FormatException('رابط التلاوة غير صالح.');
    }
    return url;
  }

  static Future<Map<String, dynamic>> _get(Uri uri) async {
    final response = await http.get(uri, headers: const {'Accept': 'application/json', 'Accept-Language': 'ar'});
    if (response.statusCode != 200) {
      throw Exception('تعذر الاتصال بمكتبة التلاوات (HTTP ${response.statusCode}).');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) throw const FormatException('استجابة مكتبة التلاوات غير صالحة.');
    if (decoded['error'] != null) throw Exception('مصدر التلاوة: ${decoded['error']}');
    return decoded;
  }
}
