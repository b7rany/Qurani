import 'dart:convert';

import 'quran_source.dart';
import '../content/offline_content.dart';

class KfgqpcQuranSource extends QuranSource {
  static final Map<String, Future<List<dynamic>>> _cache = {};

  @override
  Future<List<AyahRecord>> loadPage({
    required String riwayah,
    required String edition,
    required int page,
  }) async {
    final relative = OfflineContent.riwayatFiles[riwayah];
    if (relative == null) throw const QuranSourceUnavailable();
    final fileName = relative.split('/').last;
    final cacheKey = riwayah;
    final decodedFuture = _cache.putIfAbsent(cacheKey, () async {
      final content = await OfflineContent.loadRiwayahJson(riwayah);
      final value = jsonDecode(content);
      final expectedCount = OfflineContent.riwayahRecordCounts[riwayah];
      if (value is! List || expectedCount == null || value.length != expectedCount) {
        throw const FormatException('ملف المصحف غير مكتمل أو غير صالح.');
      }
      return value;
    });
    late final List<dynamic> decoded;
    try {
      decoded = await decodedFuture;
    } catch (_) {
      _cache.remove(cacheKey);
      rethrow;
    }

    final result = <AyahRecord>[];
    for (final value in decoded) {
      if (value is! Map) continue;
      final pageText = value['page']?.toString().trim() ?? '';
      final sourcePage = int.tryParse(pageText.split('-').first.trim());
      if (sourcePage != page) continue;
      final surah = int.tryParse((value['sora'] ?? value['sura_no'])?.toString() ?? '');
      final ayah = int.tryParse(value['aya_no']?.toString() ?? '');
      var text = value['aya_text']?.toString() ?? '';
      text = text.trim().replaceFirst(RegExp(r'[\s\u00A0]*[٠-٩]+$'), '');
      final lineStart = int.tryParse(value['line_start']?.toString() ?? '') ?? 1;
      final rawLineEnd = int.tryParse(value['line_end']?.toString() ?? '') ?? lineStart;
      final lineEnd = rawLineEnd < lineStart ? 15 : rawLineEnd;
      if (surah == null || ayah == null || text.isEmpty) continue;
      result.add(AyahRecord(sura: surah, aya: ayah, text: text,
          lineStart: lineStart, lineEnd: lineEnd));
    }
    result.sort((a, b) {
      final line = a.lineStart.compareTo(b.lineStart);
      if (line != 0) return line;
      final surah = a.sura.compareTo(b.sura);
      return surah != 0 ? surah : a.aya.compareTo(b.aya);
    });
    return result;
  }
}
