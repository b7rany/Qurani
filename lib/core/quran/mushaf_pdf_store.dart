import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class MushafPdfStore {
  MushafPdfStore._();

  static const _files = <String, String>{
    'حفص عن عاصم': 'hafs_madinah_1440.pdf',
    'ورش عن نافع': 'warsh_madinah.pdf',
    'قالون عن نافع': 'qaloon_madinah.pdf',
    'شعبة عن عاصم': 'shouba_madinah.pdf',
    'السوسي عن أبي عمرو': 'soosi_madinah.pdf',
    'الدوري عن أبي عمرو': 'doori_madinah.pdf',
  };

  // Verified PDF links listed by Zadna's Mushaf library (Archive.org).
  // Bazzi and Qumbul are intentionally not listed: no matching page-scan PDF
  // was verified for those two riwayat.
  static const _urls = <String, String>{
    'حفص عن عاصم':
        'https://archive.org/download/quran-pdf-mushaf-madinah-hafs-1440/مصحف%20المدينة%20النبوية%201440-%20الحجم%20الوسط-%20جودة%20عالية.pdf',
    'ورش عن نافع':
        'https://archive.org/download/quran-pdf-warsh/مصحف%20المدينة-ورش.pdf',
    'قالون عن نافع':
        'https://archive.org/download/holy-quran-pdf/مصحف%20المدينة-قالون.pdf',
    'شعبة عن عاصم':
        'https://archive.org/download/holy-quran-pdf/مصحف%20المدينة%20-%20شعبة.pdf',
    'السوسي عن أبي عمرو':
        'https://archive.org/download/holy-quran-pdf/مصحف%20المدينة-السوسي.pdf',
    'الدوري عن أبي عمرو':
        'https://archive.org/download/holy-quran-pdf/مصحف%20المدينة-الدوري.pdf',
  };

  static bool supports(String riwayah) => _urls.containsKey(riwayah) && _files.containsKey(riwayah);

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory(root.path + '/qurani_library/mushaf_pages');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  static Future<File?> existingFile(String riwayah) async {
    final name = _files[riwayah];
    if (name == null) return null;
    final file = File((await _directory()).path + '/' + name);
    if (!await file.exists() || await file.length() < 1024) return null;
    final header = await file.openRead(0, 5).fold<List<int>>(
      <int>[],
      (bytes, chunk) => bytes..addAll(chunk),
    );
    if (String.fromCharCodes(header) != '%PDF-') return null;
    return file;
  }

  static Future<File> download(
    String riwayah, {
    void Function(int received, int? total)? onProgress,
  }) async {
    final url = _urls[riwayah];
    final name = _files[riwayah];
    if (url == null || name == null) {
      throw ArgumentError('لا يوجد ملف PDF لهذه الرواية.');
    }
    final directory = await _directory();
    final target = File(directory.path + '/' + name);
    final temp = File(target.path + '.part');
    if (await temp.exists()) await temp.delete();

    final client = http.Client();
    try {
      final response = await client.send(http.Request('GET', Uri.parse(url)));
      if (response.statusCode != 200) {
        throw HttpException('فشل المصدر (HTTP ' + response.statusCode.toString() + ')');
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
        throw const FormatException('ملف PDF لم يكتمل تنزيله.');
      }
      final header = await temp.openRead(0, 5).fold<List<int>>(
        <int>[],
        (bytes, chunk) => bytes..addAll(chunk),
      );
      if (String.fromCharCodes(header) != '%PDF-' || received < 1024) {
        throw const FormatException('الملف الذي وصل ليس مصحف PDF صالحاً.');
      }
      if (await target.exists()) await target.delete();
      await temp.rename(target.path);
      return target;
    } catch (_) {
      if (await temp.exists()) await temp.delete();
      rethrow;
    } finally {
      client.close();
    }
  }
}
