import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/services.dart';

import 'hadith_content_installer.dart';

typedef DownloadProgress = void Function(int received, int? total);

class OfflineContent {
  OfflineContent._();

  static const quranDbUrl =
      'https://huggingface.co/datasets/tafsircenter/tafsir-mcp-data/resolve/dbbfa77518a724a10e72d8d7fd48d2d36a50fa9e/quran.db';

  static const riwayahRecordCounts = <String, int>{
    'حفص عن عاصم': 6236,
    'ورش عن نافع': 6214,
    'قالون عن نافع': 6214,
    'شعبة عن عاصم': 6236,
    'الدوري عن أبي عمرو': 6217,
    'السوسي عن أبي عمرو': 6217,
    'البزي عن ابن كثير': 6220,
    'قنبل عن ابن كثير': 6220,
  };

  static const riwayatFiles = <String, String>{
    'حفص عن عاصم': 'hafs/data/hafsData_v18.json',
    'ورش عن نافع': 'warsh/data/warshData_v10.json',
    'قالون عن نافع': 'qaloon/data/QaloonData_v10.json',
    'شعبة عن عاصم': 'shouba/data/ShoubaData08.json',
    'الدوري عن أبي عمرو': 'doori/data/DooriData_v09.json',
    'السوسي عن أبي عمرو': 'soosi/data/SoosiData09.json',
    'البزي عن ابن كثير': 'bazzi/data/BazziData_v07.json',
    'قنبل عن ابن كثير': 'qumbul/data/QumbulData_v07.json',
  };

  static const _quranBase =
      'https://raw.githubusercontent.com/thetruetruth/quran-data-kfgqpc/281dbbe8eed1370daa5a023b6cd81655cbfd6473/';

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/qurani_library');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<File> _file(String name) async =>
      File('${(await _directory()).path}/$name');

  static Future<bool> hasQuranDatabase() async =>
      (await _file('quran.db')).exists();

  static Future<bool> hasHadithDatabase() async =>
      (await _file('hadiths.db')).exists();

  static Future<bool> hasRiwayah(String riwayah) async {
    final slug = riwayatFiles[riwayah];
    if (slug == null) return false;
    final name = slug.split('/').last.replaceAll('.json', '');
    try {
      await rootBundle.load('assets/quran/${slug.split('/').last}');
      return true;
    } catch (_) {
      return (await _file('quran_$name.json')).exists();
    }
  }

  static Future<void> _download(
    String url,
    File target, {
    String? expectedSha256,
    DownloadProgress? onProgress,
  }) async {
    final temp = File('${target.path}.part');
    if (await temp.exists()) await temp.delete();
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(url));
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw HttpException('تعذر تنزيل المحتوى (HTTP ${response.statusCode})');
      }
      final total = response.contentLength;
      var received = 0;
      final sink = temp.openWrite();
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
      await sink.flush();
      await sink.close();
      if (total != null && received != total) {
        throw const FormatException('ملف المحتوى غير مكتمل.');
      }
      if (expectedSha256 != null) {
        final digest = await sha256.bind(temp.openRead()).first;
        if (digest.toString() != expectedSha256) {
          throw const FormatException('فشل التحقق من سلامة ملف المحتوى.');
        }
      }
      if (await target.exists()) await target.delete();
      await temp.rename(target.path);
    } catch (_) {
      if (await temp.exists()) await temp.delete();
      rethrow;
    } finally {
      client.close();
    }
  }

  static Future<void> downloadRiwayah(
    String riwayah, {
    DownloadProgress? onProgress,
  }) async {
    final relative = riwayatFiles[riwayah];
    if (relative == null) throw ArgumentError('رواية غير مدعومة');
    final name = relative.split('/').last.replaceAll('.json', '');
    final target = await _file('quran_$name.json');
    final temp = await _file('quran_$name.json.new');
    if (await temp.exists()) await temp.delete();
    await _download('$_quranBase$relative', temp, onProgress: onProgress);
    try {
      final decoded = jsonDecode(await temp.readAsString());
      final expectedCount = riwayahRecordCounts[riwayah]!;
      if (decoded is! List || decoded.length != expectedCount) {
        throw FormatException('ملف الرواية غير مكتمل: المتوقع $expectedCount سجلاً.');
      }
      final seen = <String>{};
      for (final item in decoded) {
        if (item is! Map) throw const FormatException('سجل آية غير صالح.');
        final surah = int.tryParse((item['sora'] ?? item['sura_no'])?.toString() ?? '');
        final ayah = int.tryParse(item['aya_no']?.toString() ?? '');
        final pageText = item['page']?.toString().trim() ?? '';
        final pageParts = pageText.split('-');
        final pageStart = int.tryParse(pageParts.first.trim());
        final pageEnd = pageParts.length == 2
            ? int.tryParse(pageParts.last.trim())
            : pageStart;
        final lineStart = int.tryParse(item['line_start']?.toString() ?? '');
        final lineEnd = int.tryParse(item['line_end']?.toString() ?? '');
        final text = item['aya_text']?.toString().trim() ?? '';
        if (surah == null || surah < 1 || surah > 114 ||
            ayah == null || ayah < 1 ||
            pageStart == null || pageEnd == null ||
            pageStart < 1 || pageEnd > 604 || pageEnd < pageStart ||
            lineStart == null || lineStart < 1 || lineStart > 15 ||
            lineEnd == null || lineEnd < 1 || lineEnd > 15 ||
            text.isEmpty) {
          throw const FormatException('ملف الرواية يحتوي بيانات آية ناقصة أو غير صالحة.');
        }
        if (!seen.add('$surah:$ayah')) {
          throw FormatException('آية مكررة في ملف الرواية: $surah:$ayah');
        }
      }
      if (seen.length != expectedCount) {
        throw const FormatException('لم يجتز ملف الرواية فحص اكتمال السجلات.');
      }
      if (await target.exists()) await target.delete();
      await temp.rename(target.path);
    } catch (_) {
      if (await temp.exists()) await temp.delete();
      rethrow;
    }
  }

  static Future<void> downloadQuranLibrary({
    DownloadProgress? onProgress,
  }) async {
    final target = await _file('quran.db');
    final temp = await _file('quran.db.new');
    if (await temp.exists()) await temp.delete();
    await _download(quranDbUrl, temp, onProgress: onProgress);
    Database? db;
    try {
      db = await openDatabase(temp.path, readOnly: true);
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table'",
      );
      final names = tables.map((e) => e['name']).toSet();
      final requiredTables = const [
        'tafsir_moyassar', 'tafsir_saadi', 'tafsir_tabary',
        'tafsir_katheer', 'tafsir_baghawy', 'QuranTafseer',
        'ayah_content_nozool',
      ];
      for (final table in requiredTables) {
        if (!names.contains(table)) {
          throw FormatException('قاعدة القرآن تفتقد جدول $table.');
        }
      }
      final integrity = await db.rawQuery('PRAGMA integrity_check');
      if (integrity.isEmpty || integrity.first.values.first != 'ok') {
        throw const FormatException('قاعدة بيانات التفسير تالفة.');
      }
      for (final table in const [
        'tafsir_moyassar', 'tafsir_saadi', 'tafsir_tabary',
        'tafsir_katheer', 'tafsir_baghawy', 'QuranTafseer',
      ]) {
        final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM "$table"'),
        ) ?? 0;
        if (count < 6236) {
          throw FormatException('بيانات $table غير مكتملة: $count من 6236.');
        }
      }
      final asbabCount = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM ayah_content_nozool'),
      ) ?? 0;
      if (asbabCount < 201) {
        throw FormatException('بيانات أسباب النزول غير مكتملة: $asbabCount من 201.');
      }
    } catch (_) {
      if (db != null) await db.close();
      if (await temp.exists()) await temp.delete();
      rethrow;
    }
    await db.close();
    if (await target.exists()) await target.delete();
    await temp.rename(target.path);
  }

  static Future<void> downloadHadithLibrary({
    DownloadProgress? onProgress,
  }) => HadithContentInstaller.install(onProgress: onProgress);


  static Future<Database> openQuranDatabase() async {
    final file = await _file('quran.db');
    if (!await file.exists()) throw StateError('يجب تنزيل مكتبة القرآن أولاً.');
    return openDatabase(file.path, readOnly: true);
  }

  static Future<Database> openHadithDatabase() async {
    final file = await _file('hadiths.db');
    if (!await file.exists()) throw StateError('يجب تنزيل مكتبة الحديث أولاً.');
    return openDatabase(file.path, readOnly: true);
  }

  static Future<String?> tafsir({
    required int surah,
    required int ayah,
    required String source,
  }) async {
    final db = await openQuranDatabase();
    try {
      final row = switch (source) {
        'الميسر' => await db.query('tafsir_moyassar',
            columns: ['tafsir'], where: 'sura = ? AND aya = ?',
            whereArgs: [surah, ayah], limit: 1),
        'السعدي' => await db.query('tafsir_saadi',
            columns: ['tafsir'], where: 'sura = ? AND aya = ?',
            whereArgs: [surah, ayah], limit: 1),
        'المختصر' => await db.query('QuranTafseer',
            columns: ['Mukhtasarar'], where: 'surahNo = ? AND ayahNo = ?',
            whereArgs: [surah, ayah], limit: 1),
        'ابن كثير' => await db.query('tafsir_katheer', columns: ['tafsir'],
            where: 'sura = ? AND aya = ?', whereArgs: [surah, ayah], limit: 1),
        'الطبري' => await db.query('tafsir_tabary', columns: ['tafsir'],
            where: 'sura = ? AND aya = ?', whereArgs: [surah, ayah], limit: 1),
        'البغوي' => await db.query('tafsir_baghawy', columns: ['tafsir'],
            where: 'sura = ? AND aya = ?', whereArgs: [surah, ayah], limit: 1),
        _ => const <Map<String, Object?>>[],
      };
      if (row.isEmpty) return null;
      final key = source == 'المختصر' ? 'Mukhtasarar' : 'tafsir';
      return row.first[key]?.toString();
    } finally {
      await db.close();
    }
  }

  static Future<String?> asbabAlNuzul({
    required int surah,
    required int ayah,
  }) async {
    final db = await openQuranDatabase();
    try {
      final columns = await db.rawQuery('PRAGMA table_info(ayah_content_nozool)');
      final names = columns.map((e) => e['name'].toString()).toSet();
      final surahColumn = names.contains('surahNo') ? 'surahNo' : 'sura';
      final ayahColumn = names.contains('ayahNo') ? 'ayahNo' : 'aya';
      final row = await db.query('ayah_content_nozool',
          where: '$surahColumn = ? AND $ayahColumn = ?',
          whereArgs: [surah, ayah], limit: 1);
      if (row.isEmpty) return null;
      final ignored = {surahColumn, ayahColumn, 'id'};
      return row.first.entries
          .where((e) => !ignored.contains(e.key) && e.value != null)
          .map((e) => e.value.toString())
          .where((s) => s.trim().isNotEmpty)
          .join('\n\n');
    } finally {
      await db.close();
    }
  }

  static String _normalizeArabic(String value) => value
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static Future<List<Map<String, Object?>>> searchHadith({
    required String collectionId,
    String query = '',
    int limit = 100,
    int offset = 0,
  }) async {
    final db = await openHadithDatabase();
    try {
      final normalizedQuery = _normalizeArabic(query);
      if (normalizedQuery.isEmpty) {
        return await db.query('hadiths',
            columns: ['hadith_number', 'reference', 'text_ar', 'narrator'],
            where: 'collection_id = ?', whereArgs: [collectionId],
            orderBy: 'ord', limit: limit, offset: offset);
      }
      return await db.query('hadiths',
          columns: ['hadith_number', 'reference', 'text_ar', 'narrator'],
          where: 'collection_id = ? AND (text_plain LIKE ? OR reference LIKE ? OR hadith_number LIKE ?)',
          whereArgs: [collectionId, '%$normalizedQuery%', '%${query.trim()}%', '%${query.trim()}%'],
          orderBy: 'ord', limit: limit, offset: offset);
    } finally {
      await db.close();
    }
  }
}
