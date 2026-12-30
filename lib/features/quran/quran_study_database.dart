import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

typedef QuranDownloadProgress = void Function(int received, int total);

class QuranStudyDatabase {
  QuranStudyDatabase._();

  static const databaseSizeBytes = 224395264;
  static const _sha256 = '10e61f615ab5e6a3440e8ecc8ba1dc2273d12cd9048752760fe53a44d191cc27';
  static const _downloadUrl = 'https://huggingface.co/datasets/tafsircenter/tafsir-mcp-data/resolve/dbbfa77518a724a10e72d8d7fd48d2d36a50fa9e/quran.db?download=true';

  static Database? _database;
  static Future<Database>? _opening;

  static Future<File> _databaseFile() async {
    final directory = await getApplicationSupportDirectory();
    return File('${directory.path}/quran-study.db');
  }

  static Future<bool> isInstalled() async {
    final file = await _databaseFile();
    return await file.exists() && await file.length() > 1000000;
  }

  static Future<void> download({required QuranDownloadProgress onProgress}) async {
    final target = await _databaseFile();
    final partial = File('${target.path}.part');
    await target.parent.create(recursive: true);
    if (await partial.exists()) await partial.delete();

    final client = http.Client();
    IOSink? sink;
    try {
      final request = http.Request('GET', Uri.parse(_downloadUrl));
      request.headers['User-Agent'] = 'Qurani/1.0 (+https://github.com/b7rany/Qurani)';
      final response = await client.send(request);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('تعذر تنزيل قاعدة البيانات (HTTP ${response.statusCode}).');
      }
      final total = response.contentLength ?? databaseSizeBytes;
      var received = 0;
      sink = partial.openWrite();
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        onProgress(received, total);
      }
      await sink.flush();
      await sink.close();
      sink = null;

      final digest = await sha256.bind(partial.openRead()).first;
      if (digest.toString() != _sha256) {
        throw const FormatException('فشل التحقق من سلامة قاعدة البيانات (SHA-256).');
      }
      if (await target.exists()) await target.delete();
      await partial.rename(target.path);
      await close();
    } catch (_) {
      await sink?.close();
      if (await partial.exists()) await partial.delete();
      rethrow;
    } finally {
      client.close();
    }
  }

  static Future<Database> _open() async {
    if (_database != null && _database!.isOpen) return _database!;
    final file = await _databaseFile();
    if (!await file.exists()) throw StateError('قاعدة البيانات غير مثبتة.');
    return openDatabase(file.path, readOnly: true, singleInstance: false);
  }

  static Future<Database> database() {
    return _opening ??= _open().then((db) {
      _database = db;
      return db;
    }).whenComplete(() => _opening = null);
  }

  static Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) await db.close();
  }

  static Future<Map<String, dynamic>> readAyah({required int surah, required int ayah, required int page}) async {
    final db = await database();

    Future<String?> readText(String sql) async {
      final rows = await db.rawQuery(sql, [surah, ayah]);
      if (rows.isEmpty) return null;
      return rows.first.values.first?.toString();
    }

    final tafsirQueries = <String, String>{
      'تفسير الطبري': 'SELECT tafsir FROM tafsir_tabary WHERE sura = ? AND aya = ?',
      'تفسير ابن كثير': 'SELECT tafsir FROM tafsir_katheer WHERE sura = ? AND aya = ?',
      'تفسير البغوي': 'SELECT tafsir FROM tafsir_baghawy WHERE sura = ? AND aya = ?',
      'تفسير السعدي': 'SELECT tafsir FROM tafsir_saadi WHERE sura = ? AND aya = ?',
      'التفسير الميسر': 'SELECT tafsir FROM tafsir_moyassar WHERE sura = ? AND aya = ?',
      'المختصر في التفسير': 'SELECT Mukhtasarar FROM QuranTafseer WHERE surahNo = ? AND ayahNo = ?',
    };
    final tafsirs = <Map<String, String>>[];
    for (final entry in tafsirQueries.entries) {
      final text = await readText(entry.value);
      if (text != null && text.trim().isNotEmpty) tafsirs.add({'title': entry.key, 'text': text});
    }

    final nuzool = await readText('SELECT nozoolInfo FROM ayah_content_nozool WHERE surahNo = ? AND ayahNo = ?');
    final tajweed = await readText('SELECT tajweed FROM ayah_content_tajweed WHERE surahNo = ? AND ayahNo = ?');
    final irab = await readText('SELECT irabAyah1 FROM ayah_content_irab WHERE surahNo = ? AND ayahNo = ?');

    final words = await db.rawQuery(
      'SELECT r.word, m.meaning, i.irabMushakkal AS irab, s.sarf, ws.root '
      'FROM word_content_rasm r '
      'LEFT JOIN word_content_meaning m ON m.surahNo=r.surahNo AND m.ayahNo=r.ayahNo AND m.wordNo=r.wordNo '
      'LEFT JOIN word_content_irab i ON i.surahNo=r.surahNo AND i.ayahNo=r.ayahNo AND i.wordNo=r.wordNo '
      'LEFT JOIN word_content_sarf s ON s.surahNo=r.surahNo AND s.ayahNo=r.ayahNo AND s.wordNo=r.wordNo '
      'LEFT JOIN word_statistics ws ON ws.surahNo=r.surahNo AND ws.ayahNo=r.ayahNo AND ws.wordNo=r.wordNo '
      'WHERE r.surahNo = ? AND r.ayahNo = ? ORDER BY r.wordNo',
      [surah, ayah],
    );
    final qiraat = await db.rawQuery(
      "SELECT wordNo, content, note FROM qeraat_info WHERE surahNo = ? AND ayahNo = ? AND content LIKE '@%' ORDER BY wordNo",
      [surah, ayah],
    );
    final surahInfo = await db.rawQuery(
      'SELECT surahNameInfo, surahNujoolInfo, surahFadael, surahGoals FROM surah_content WHERE surahNo = ?',
      [surah],
    );
    final surahStats = await db.rawQuery(
      'SELECT surahName, makkiMadani, revelationSeq, ayahCount, wordCount, charCount, uniqueAyahCount, repeatedAyahs, sujud, longestWord, mostFreqWord FROM surah_stats WHERE surahNo = ?',
      [surah],
    );
    final pageFawaed = await db.rawQuery(
      'SELECT content FROM mokhtasar_fawaed WHERE page = ? ORDER BY rowid',
      [page],
    );

    return {
      'tafsirs': tafsirs,
      'nuzool': nuzool,
      'tajweed': tajweed,
      'irab': irab,
      'words': words,
      'qiraat': qiraat,
      'surahInfo': surahInfo.isEmpty ? <String, Object?>{} : surahInfo.first,
      'surahStats': surahStats.isEmpty ? <String, Object?>{} : surahStats.first,
      'pageFawaed': pageFawaed.map((row) => row['content']).where((value) => value != null).toList(),
    };
  }
  static Future<List<Map<String, Object?>>> searchByMeaning(String query, {int limit = 100}) async {
    final normalized = query.trim();
    if (normalized.length < 2) return const [];
    final database = await QuranStudyDatabase.database();
    final pattern = '%$normalized%';
    final rows = await database.rawQuery(
      'SELECT r.surahNo, r.ayahNo, r.wordNo, r.word, m.meaning '
      'FROM word_content_meaning m '
      'JOIN word_content_rasm r ON r.surahNo=m.surahNo AND r.ayahNo=m.ayahNo AND r.wordNo=m.wordNo '
      'WHERE m.meaning LIKE ? OR r.word LIKE ? '
      'ORDER BY r.surahNo, r.ayahNo, r.wordNo LIMIT ?',
      [pattern, pattern, limit],
    );
    return rows;
  }

}
