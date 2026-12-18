import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

typedef HadithInstallProgress = void Function(int received, int? total);

class HadithContentInstaller {
  HadithContentInstaller._();

  static const _url =
      'https://github.com/samt-qa/open-hadith-data/releases/download/v0.1.0/open-hadith-data-0.1.0.zip';
  static const _sha256 =
      '7d3a5f32f9a509affbb6921b8bbeaf589261e844a1e9db2a2779ea7797f20d7d';
  static const _expectedCounts = {'bukhari': 7481, 'muslim': 7733};

  static Future<void> install({HadithInstallProgress? onProgress}) async {
    final docs = await getApplicationDocumentsDirectory();
    final root = Directory('${docs.path}/qurani_library');
    if (!await root.exists()) await root.create(recursive: true);
    final zipFile = File('${root.path}/hadith-source.zip');
    final tempDb = File('${root.path}/hadiths.new.db');
    final finalDb = File('${root.path}/hadiths.db');

    await _download(zipFile, onProgress);
    final extracted = <String, File>{};
    final zipInput = InputFileStream(zipFile.path);
    try {
      final archive = ZipDecoder().decodeStream(zipInput, verify: true, throwOnError: true);
      for (final entry in archive.files) {
        if (!entry.isFile) continue;
        final key = entry.name.endsWith('/jsonl/bukhari.jsonl.gz') || entry.name == 'jsonl/bukhari.jsonl.gz'
            ? 'bukhari'
            : entry.name.endsWith('/jsonl/muslim.jsonl.gz') || entry.name == 'jsonl/muslim.jsonl.gz'
                ? 'muslim'
                : null;
        if (key == null) continue;
        final target = File('${root.path}/$key.jsonl.gz');
        final output = OutputFileStream(target.path);
        entry.writeContent(output);
        output.closeSync();
        extracted[key] = target;
      }
    } finally {
      zipInput.closeSync();
    }
    if (extracted.length != 2) {
      throw const FormatException('حزمة الحديث لا تحتوي ملفي الصحيحين المطلوبين.');
    }

    if (await tempDb.exists()) await tempDb.delete();
    final db = await openDatabase(tempDb.path, version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE hadiths (
            id TEXT PRIMARY KEY,
            collection_id TEXT NOT NULL,
            ord INTEGER NOT NULL,
            hadith_number TEXT NOT NULL,
            reference TEXT NOT NULL,
            text_ar TEXT NOT NULL,
            text_plain TEXT NOT NULL,
            isnad_ar TEXT,
            matn_ar TEXT,
            narrator TEXT
          )
        ''');
        await database.execute('CREATE INDEX idx_hadith_collection_number ON hadiths(collection_id, ord)');
        await database.execute('CREATE INDEX idx_hadith_collection_text ON hadiths(collection_id, text_plain)');
        await database.execute('CREATE TABLE collections (id TEXT PRIMARY KEY, total_hadiths INTEGER NOT NULL)');
      });

    try {
      for (final collection in const ['bukhari', 'muslim']) {
        final plain = File('${root.path}/$collection.jsonl');
        final input = InputFileStream(extracted[collection]!.path);
        final output = OutputFileStream(plain.path);
        final valid = GZipDecoder().decodeStream(input, output, verify: true);
        input.closeSync();
        output.closeSync();
        if (!valid) throw FormatException('ملف $collection مضغوط تالف.');

        var sequence = 0;
        var inserted = 0;
        var batch = db.batch();
        await for (final line in plain.openRead().transform(utf8.decoder).transform(const LineSplitter())) {
          if (line.trim().isEmpty) continue;
          final decoded = jsonDecode(line);
          if (decoded is! Map<String, dynamic>) continue;
          // The source JSONL also contains kitab and bab metadata records.
          // Only hadith records belong in the searchable hadith table.
          if (decoded['type'] != 'hadith') continue;
          if ((decoded['collection'] ?? collection).toString() != collection) {
            throw FormatException('سجل من مجموعة أخرى داخل ملف $collection.');
          }
          final text = (decoded['text'] ?? '').toString();
          if (text.trim().isEmpty) throw FormatException('نص حديث فارغ في $collection.');
          sequence++;
          final id = (decoded['id'] ?? '$collection:$sequence').toString();
          final printedNumber = decoded['number'] ??
              ((decoded['numbers'] is Map && (decoded['numbers']['printed'] is List) && decoded['numbers']['printed'].isNotEmpty)
                  ? decoded['numbers']['printed'].first
                  : null);
          final displayNumber = printedNumber?.toString() ?? 'غير مرقم';
          final kitab = decoded['kitab'];
          final bab = decoded['bab'];
          final kitabTitle = kitab is Map ? (kitab['title'] ?? '').toString() : '';
          final babTitle = bab is Map ? (bab['title'] ?? '').toString() : '';
          final reference = [kitabTitle, babTitle].where((value) => value.trim().isNotEmpty).join(' — ');
          final narrators = decoded['narrators'];
          final narrator = narrators is List
              ? narrators.whereType<Map>().map((item) => (item['name'] ?? '').toString()).where((name) => name.trim().isNotEmpty).join('، ')
              : '';
          batch.insert('hadiths', {
            'id': id,
            'collection_id': collection,
            'ord': sequence,
            'hadith_number': displayNumber,
            'reference': reference,
            'text_ar': text,
            'text_plain': _normalizeArabic((decoded['text_plain'] ?? text).toString()),
            'isnad_ar': (decoded['isnad'] ?? '').toString(),
            'matn_ar': (decoded['matn'] ?? '').toString(),
            'narrator': narrator,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
          inserted++;
          if (inserted % 500 == 0) {
            await batch.commit(noResult: true);
            batch = db.batch();
          }
        }
        await batch.commit(noResult: true);
        final stored = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM hadiths WHERE collection_id = ?', [collection])) ?? 0;
        if (inserted != _expectedCounts[collection] || stored != _expectedCounts[collection]) {
          throw FormatException('عدد أحاديث $collection غير مطابق للمصدر: أُدخل $inserted وحُفظ $stored.');
        }
        await db.insert('collections', {
          'id': collection,
          'total_hadiths': inserted,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        await plain.delete();
        await extracted[collection]!.delete();
      }
    } catch (_) {
      await db.close();
      if (await tempDb.exists()) await tempDb.delete();
      rethrow;
    }
    await db.close();
    if (await finalDb.exists()) await finalDb.delete();
    await tempDb.rename(finalDb.path);
    if (await zipFile.exists()) await zipFile.delete();
  }

  static String _normalizeArabic(String value) => value
      .replaceAll(RegExp(r'[\\u064B-\\u065F\\u0670\\u0640]'), '')
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'\\s+'), ' ')
      .trim();

  static Future<void> _download(File target, HadithInstallProgress? onProgress) async {
    final part = File('${target.path}.part');
    if (await part.exists()) await part.delete();
    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(_url));
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw HttpException('تعذر تنزيل بيانات الصحيحين (HTTP ${response.statusCode})');
      }
      final sink = part.openWrite();
      var received = 0;
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, response.contentLength);
      }
      await sink.flush();
      await sink.close();
      if (response.contentLength != null && received != response.contentLength) {
        throw const FormatException('تنزيل بيانات الصحيحين غير مكتمل.');
      }
      final digest = await sha256.bind(part.openRead()).first;
      if (digest.toString() != _sha256) {
        throw const FormatException('فشل التحقق من بصمة حزمة الصحيحين.');
      }
      if (await target.exists()) await target.delete();
      await part.rename(target.path);
    } catch (_) {
      if (await part.exists()) await part.delete();
      rethrow;
    } finally {
      client.close();
    }
  }
}
