import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'quran_source.dart';
import '../content/offline_content.dart';

class KfgqpcQuranSource extends QuranSource {
  @override
  Future<List<AyahRecord>> loadPage({
    required String riwayah,
    required String edition,
    required int page,
  }) async {
    final relative = OfflineContent.riwayatFiles[riwayah];
    if (relative == null) throw const QuranSourceUnavailable();
    final fileName = relative.split('/').last.replaceAll('.json', '');
    final root = await getApplicationDocumentsDirectory();
    final file = File('${root.path}/qurani_library/quran_$fileName.json');
    if (!await file.exists()) throw const QuranSourceUnavailable();
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) throw const FormatException('ملف المصحف غير صالح.');
    final result = <AyahRecord>[];
    for (final value in decoded) {
      if (value is! Map) continue;
      final rawPage = value['page']?.toString() ?? '';
      final pageParts = rawPage.split(RegExp(r'[-–—]'));
      final start = int.tryParse(pageParts.first.trim());
      final end = pageParts.length > 1 ? int.tryParse(pageParts.last.trim()) : start;
      if (start == null || page < start || page > (end ?? start)) continue;
      final surah = int.tryParse((value['sora'] ?? value['sura_no'])?.toString() ?? '');
      final ayah = int.tryParse(value['aya_no']?.toString() ?? '');
      var text = value['aya_text']?.toString() ?? '';
      text = text.trim().replaceFirst(RegExp(r'[\\s\\u00A0]*[٠-٩]+
    }
    return result;
  }
}
), '');
      final lineStart = int.tryParse(value['line_start']?.toString() ?? '') ?? 1;
      final lineEnd = int.tryParse(value['line_end']?.toString() ?? '') ?? lineStart;
      if (surah == null || ayah == null || text.isEmpty) continue;
      result.add(AyahRecord(sura: surah, aya: ayah, text: text, lineStart: lineStart, lineEnd: lineEnd));
    }
    return result;
  }
}
