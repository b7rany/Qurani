import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/services.dart';

import 'resumable_download.dart';

typedef DownloadProgress = void Function(int received, int? total);

class OfflineContent {
  OfflineContent._();

  static const riwayahRecordCounts = <String, int>{
    'حفص عن عاصم': 6236,
  };

  static const riwayatFiles = <String, String>{
    'حفص عن عاصم': 'hafs/data/hafsData_v18.json',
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

  static Future<bool> hasQuranDatabase() async {
    if (await (await _file('quran.db')).exists()) return true;
    try {
      await rootBundle.load('assets/quran/quran.db');
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> ensureQuranDatabaseInstalled() async {
    if (await (await _file('quran.db')).exists()) return;
    await downloadQuranLibrary();
  }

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

  static Future<String> loadRiwayahJson(String riwayah) async {
    final relative = riwayatFiles[riwayah];
    if (relative == null) throw ArgumentError('رواية غير مدعومة');
    final name = relative.split('/').last.replaceAll('.json', '');
    final local = await _file('quran_$name.json');
    if (await local.exists()) return local.readAsString();
    return rootBundle.loadString('assets/quran/${relative.split('/').last}');
  }

  static Future<void> _download(
    String url,
    File target, {
    String? expectedSha256,
    DownloadProgress? onProgress,
  }) async {
    final temp = File('${target.path}.part');
    try {
      await ResumableDownload.fetch(Uri.parse(url), temp, onProgress: onProgress);
      if (expectedSha256 != null) {
        final digest = await sha256.bind(temp.openRead()).first;
        if (digest.toString() != expectedSha256) {
          throw const FormatException('فشل التحقق من سلامة ملف المحتوى.');
        }
      }
    } on FormatException {
      if (await temp.exists()) await temp.delete();
      rethrow;
    }
    if (await target.exists()) await target.delete();
    await temp.rename(target.path);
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
    // The tafsir database is bundled into the APK by CI. Copy it locally
    // on first use so reading and searching never depend on a network URL.
    try {
      final bundled = await rootBundle.load('assets/quran/quran.db');
      final bytes = bundled.buffer.asUint8List(
        bundled.offsetInBytes,
        bundled.lengthInBytes,
      );
      final sink = temp.openWrite();
      sink.add(bytes);
      await sink.flush();
      await sink.close();
      onProgress?.call(bytes.length, bytes.length);
    } catch (_) {
      if (await temp.exists()) await temp.delete();
      throw StateError('قاعدة القرآن والتفاسير وأسباب النزول غير مضمّنة في نسخة التطبيق.');
    }
    Database? db;
    try {
      db = await openDatabase(temp.path, readOnly: true);
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table'",
      );
      final names = tables.map((e) => e['name']).toSet();
      final requiredTables = const [
        'tafsir_moyassar', 'QuranTafseer', 'ayah_content_nozool',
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
      for (final table in const ['tafsir_moyassar', 'QuranTafseer']) {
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


  static Future<Database> openQuranDatabase() async {
    await ensureQuranDatabaseInstalled();
    final file = await _file('quran.db');
    if (!await file.exists()) throw StateError('يجب تنزيل مكتبة القرآن أولاً.');
    return openDatabase(file.path, readOnly: true);
  }

  // واجهة قرآني تعرض التفسير الميسر والمختصر فقط.
  static const _tafsirColumnHints = <String, List<String>>{
    'المختصر': ['mukhtasar'],
  };

  /// أسماء التفاسير الموجودة فعلاً في القاعدة المنزّلة، بالترتيب المعروض.
  static Future<Map<String, String>> _tafsirColumns(Database db) async {
    final info = await db.rawQuery('PRAGMA table_info(QuranTafseer)');
    final result = <String, String>{};
    for (final row in info) {
      final column = row['name'].toString();
      final lower = column.toLowerCase();
      for (final entry in _tafsirColumnHints.entries) {
        if (result.containsKey(entry.key)) continue;
        if (entry.value.any(lower.contains)) {
          result[entry.key] = column;
          break;
        }
      }
    }
    return result;
  }

  static Future<List<String>> availableTafsirSources() async {
    final db = await openQuranDatabase();
    try {
      return ['الميسر', ...(await _tafsirColumns(db)).keys];
    } finally {
      await db.close();
    }
  }

  static Future<String?> tafsir({
    required int surah,
    required int ayah,
    required String source,
  }) async {
    final db = await openQuranDatabase();
    try {
      if (source == 'الميسر') {
        final row = await db.query('tafsir_moyassar',
            columns: ['tafsir'], where: 'sura = ? AND aya = ?',
            whereArgs: [surah, ayah], limit: 1);
        return row.isEmpty ? null : row.first['tafsir']?.toString();
      }
      final column = (await _tafsirColumns(db))[source];
      if (column == null) return null;
      final row = await db.query('QuranTafseer',
          columns: [column], where: 'surahNo = ? AND ayahNo = ?',
          whereArgs: [surah, ayah], limit: 1);
      return row.isEmpty ? null : row.first[column]?.toString();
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


  static String _normalizeSearchText(String value) => value
      .replaceAll(RegExp(r'[\\u064B-\\u065F\\u0670\\u0640]'), '')
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'\\s+'), ' ')
      .trim();

  /// Searches the bundled/local tafsir and asbab database without network access.
  static Future<List<Map<String, dynamic>>> searchLibrary(
    String query, {
    int limit = 100,
  }) async {
    final normalized = _normalizeSearchText(query);
    if (normalized.length < 2) return const [];
    final db = await openQuranDatabase();
    final results = <Map<String, dynamic>>[];

    Future<void> collect({
      required String table,
      required String surahColumn,
      required String ayahColumn,
      required List<String> textColumns,
      required String source,
      required String kind,
    }) async {
      final columns = <String>{surahColumn, ayahColumn, ...textColumns}.toList();
      final rows = await db.query(table, columns: columns);
      for (final row in rows) {
        final surah = int.tryParse(row[surahColumn]?.toString() ?? '');
        final ayah = int.tryParse(row[ayahColumn]?.toString() ?? '');
        if (surah == null || surah < 1 || surah > 114 ||
            ayah == null || ayah < 1) {
          continue;
        }
        for (final column in textColumns) {
          final value = row[column]?.toString().trim() ?? '';
          if (value.isEmpty || !_normalizeSearchText(value).contains(normalized)) {
            continue;
          }
          results.add({
            'kind': kind,
            'source': source,
            'sura': surah,
            'aya': ayah,
            'text': value.length > 700 ? '${value.substring(0, 700)}…' : value,
          });
          if (results.length >= limit) return;
        }
        if (results.length >= limit) return;
      }
    }

    try {
      await collect(
        table: 'tafsir_moyassar',
        surahColumn: 'sura',
        ayahColumn: 'aya',
        textColumns: const ['tafsir'],
        source: 'التفسير الميسر',
        kind: 'tafsir',
      );

      final tafsirInfo = await db.rawQuery('PRAGMA table_info(QuranTafseer)');
      final tafsirNames = tafsirInfo.map((e) => e['name'].toString()).toSet();
      if (tafsirNames.contains('surahNo') && tafsirNames.contains('ayahNo')) {
        final available = await _tafsirColumns(db);
        for (final entry in available.entries) {
          if (results.length >= limit) break;
          await collect(
            table: 'QuranTafseer',
            surahColumn: 'surahNo',
            ayahColumn: 'ayahNo',
            textColumns: [entry.value],
            source: 'التفسير ${entry.key}',
            kind: 'tafsir',
          );
        }
      }

      if (results.length < limit) {
        final asbabInfo = await db.rawQuery('PRAGMA table_info(ayah_content_nozool)');
        final names = asbabInfo.map((e) => e['name'].toString()).toSet();
        final surahColumn = names.contains('surahNo') ? 'surahNo' : 'sura';
        final ayahColumn = names.contains('ayahNo') ? 'ayahNo' : 'aya';
        if (names.contains(surahColumn) && names.contains(ayahColumn)) {
          final textColumns = asbabInfo
              .map((e) => e['name'].toString())
              .where((name) => name != surahColumn &&
                  name != ayahColumn &&
                  name.toLowerCase() != 'id')
              .toList();
          await collect(
            table: 'ayah_content_nozool',
            surahColumn: surahColumn,
            ayahColumn: ayahColumn,
            textColumns: textColumns,
            source: 'أسباب النزول',
            kind: 'asbab',
          );
        }
      }
      return results;
    } finally {
      await db.close();
    }
  }

  static Future<int> libraryStorageBytes() async {
    final dir = await _directory();
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list()) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  static Future<Map<String, dynamic>> verifyLibrarySummary() async {
    final hafsRaw = await loadRiwayahJson('حفص عن عاصم');
    final hafsList = jsonDecode(hafsRaw);
    final hafsCount = hafsList is List ? hafsList.length : 0;
    if (hafsCount != 6236) {
      throw FormatException('عدد آيات حفص غير مكتمل: $hafsCount من 6236.');
    }

    final db = await openQuranDatabase();
    try {
      final integrity = await db.rawQuery('PRAGMA integrity_check');
      if (integrity.isEmpty || integrity.first.values.first != 'ok') {
        throw const FormatException('فشل فحص سلامة قاعدة التفسير.');
      }
      final moyassarCount = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM tafsir_moyassar'),
          ) ??
          0;
      final mukhtasarCount = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM QuranTafseer'),
          ) ??
          0;
      final asbabCount = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ayah_content_nozool'),
          ) ??
          0;
      return {
        'hafsAyahs': hafsCount,
        'moyassar': moyassarCount,
        'mukhtasar': mukhtasarCount,
        'asbab': asbabCount,
      };
    } finally {
      await db.close();
    }
  }
}
