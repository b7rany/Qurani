import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class QuranpediaStudyService {
  QuranpediaStudyService._();
  static const _api = 'api.quranpedia.net';
  static const _cachePrefix = 'quranpedia_2026_12_29_';
  static final http.Client _client = http.Client();

  static Future<Map<String, dynamic>> _getCached(String key, String path, {Map<String, String>? query}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = '$_cachePrefix$key';

    // Offline-first: a previously fetched response is returned immediately.
    // This avoids waiting for a network timeout when the device is offline.
    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      try {
        final decoded = jsonDecode(cached);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } on FormatException {
        await prefs.remove(cacheKey);
      }
    }

    try {
      final uri = Uri.https(_api, path, query);
      final response = await _client.get(uri, headers: {
        'Accept': 'application/json',
        'User-Agent': 'Qurani/1.0 (offline Quran study app)',
      }).timeout(const Duration(seconds: 18));
      if (response.statusCode != 200) {
        throw HttpException('Quranpedia HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map) throw const FormatException('صيغة استجابة غير متوقعة');
      final result = Map<String, dynamic>.from(decoded);
      await prefs.setString(cacheKey, jsonEncode(result));
      return result;
    } catch (_) {
      return {'data': <dynamic>[], 'offline': true};
    }
  }

  static List<Map<String, dynamic>> _items(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! List) return const [];
    return data.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
  }


  static List<Map<String, dynamic>> _mutashabihatItems(Map<String, dynamic> response) {
    final raw = response['data'];
    if (raw is! Map) return const [];
    final data = Map<String, dynamic>.from(raw);
    final result = <Map<String, dynamic>>[];
    for (final key in ['similar', 'identical']) {
      final values = data[key];
      if (values is List) {
        for (final item in values.whereType<Map>()) {
          result.add({...Map<String, dynamic>.from(item), 'kind': key});
        }
      }
    }
    for (final key in ['same_beginning', 'same_ending', 'shared_phrases']) {
      final values = data[key];
      if (values is List) {
        for (final item in values.whereType<Map>()) {
          result.add({...Map<String, dynamic>.from(item), 'kind': key});
        }
      }
    }
    return result;
  }

  static Future<List<Map<String, dynamic>>> _bookPassages(int surah, int ayah, String kind, {int limit = 3}) async {
    final key = '$surah:$ayah';
    final catalog = await _getCached('books_${key}_$kind', '/v2/ayahs/$key/books',
      query: {'kind': kind, 'language': 'ar'});
    final books = _items(catalog).take(limit);
    final passages = await Future.wait(books.map((book) async {
      final id = book['id'];
      if (id is! int) return <String, dynamic>{};
      final result = await _getCached('book_${key}_$id', '/v2/ayahs/$key/books/$id');
      final meta = result['meta'] is Map ? Map<String, dynamic>.from(result['meta'] as Map) : <String, dynamic>{};
      return {
        'book': meta['book'] is Map ? meta['book'] : book,
        'passages': _items(result),
      };
    }));
    return passages.where((item) => (item['passages'] as List).isNotEmpty).toList();
  }

  static Future<List<Map<String, dynamic>>> loadTopics({String query = ''}) async {
    final trimmed = query.trim();
    final key = trimmed.isEmpty ? 'all_topics' : 'topic_search_${Uri.encodeComponent(trimmed)}';
    final result = await _getCached(key, '/v2/topics', query: {
      if (trimmed.isNotEmpty) 'q': trimmed,
      'per_page': '1000',
    });
    return _items(result);
  }


  static Future<List<Map<String, dynamic>>> _balaghaPassages(int surah, int ayah) async {
    final key = '$surah:$ayah';
    final catalog = await _getCached('balagha_catalog_$key', '/v2/ayahs/$key/books',
      query: {'kind': 'tafsir', 'language': 'ar', 'per_page': '100'});
    final candidates = _items(catalog).where((book) {
      final name = (book['name_ar'] ?? '').toString();
      return name.contains('الكشاف') || name.contains('مجاز القرآن') || name.contains('البلاغة');
    }).where((book) => book['has_text'] != false).take(4);
    final passages = await Future.wait(candidates.map((book) async {
      final id = book['id'];
      if (id is! int) return <String, dynamic>{};
      final result = await _getCached('balagha-$key-$id', '/v2/ayahs/$key/books/$id');
      final meta = result['meta'] is Map ? Map<String, dynamic>.from(result['meta'] as Map) : <String, dynamic>{};
      return {'book': meta['book'] is Map ? meta['book'] : book, 'passages': _items(result)};
    }));
    return passages.where((item) => (item['passages'] as List).isNotEmpty).toList();
  }

  static Future<Map<String, dynamic>> loadAyah({required int surah, required int ayah}) async {
    final key = '$surah:$ayah';
    final futures = await Future.wait<Map<String, dynamic>>([
      _getCached('topics_$key', '/v2/ayahs/$key/topics'),
      _getCached('reflections_$key', '/v2/ayahs/$key/reflections'),
      _getCached('mutashabihat_$key', '/v2/ayahs/$key/mutashabihat'),
      _getCached('word_meanings_$key', '/v2/ayahs/$key/word-meanings'),
      _getCached('qiraahs_$key', '/v2/ayahs/$key/qiraahs'),
      _getCached('syntax_$key', '/v2/ayahs/$key/syntax'),
      _getCached('words_$key', '/v2/ayahs/$key/words'),
      _getCached('tafsir_mathur_$key', '/v2/ayahs/$key/tafsir-mathur'),
    ]);
    final extra = await Future.wait<List<Map<String, dynamic>>>([
      _bookPassages(surah, ayah, 'waqf'),
      _bookPassages(surah, ayah, 'munasabah'),
      _bookPassages(surah, ayah, 'parables'),
      _bookPassages(surah, ayah, 'asbab_al_nuzul'),
      _bookPassages(surah, ayah, 'abrogation'),
    ]);
    final balagha = await _balaghaPassages(surah, ayah);
    return {
      'topics': _items(futures[0]),
      'reflections': _items(futures[1]),
      'mutashabihat': _mutashabihatItems(futures[2]),
      'tafsirMathur': _items(futures[7]),
      'wordMeanings': _items(futures[3]),
      'qiraahs': _items(futures[4]),
      'syntax': _items(futures[5]),
      'wordAnalysis': _items(futures[6]),
      'waqf': extra[0],
      'munasabah': extra[1],
      'parables': extra[2],
      'asbab': extra[3],
      'abrogation': extra[4],
      'balagha': balagha,
      'source': 'الموسوعة القرآنية Quranpedia — إصدار البيانات 2026-12-29',
    };
  }
}
