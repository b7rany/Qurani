import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class MushafPdfStore {
  MushafPdfStore._();

  static const _files = <String, String>{
    'مصحف المدينة': 'hafs_madinah_1440.pdf',
    'مصحف التجويد': 'hafs_tajweed_dar_almaarifah.pdf',
  };

  static const _urls = <String, String>{
    'مصحف المدينة':
        'https://archive.org/download/quran-pdf-mushaf-madinah-hafs-1440/مصحف%20المدينة%20النبوية%201440-%20الحجم%20الوسط-%20جودة%20عالية.pdf',
    // Assabile's download endpoint redirects to the publisher's colour-coded
    // Hafs Tajweed Mushaf PDF (Dar al-Ma'rifah, 604 printed mushaf pages).
    'مصحف التجويد':
        'https://ar.assabile.com/telecharger-le-coran-pdf/tajwid-hafs/download',
  };

  static bool supports(String edition) =>
      _urls.containsKey(edition) && _files.containsKey(edition);

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/qurani_library/mushaf_pages');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  static Future<File?> existingFile(String edition) async {
    final name = _files[edition];
    if (name == null) return null;
    final file = File('${(await _directory()).path}/$name');
    if (!await file.exists() || await file.length() < 1024) return null;
    final header = await file.openRead(0, 5).fold<List<int>>(
      <int>[],
      (bytes, chunk) => bytes..addAll(chunk),
    );
    if (String.fromCharCodes(header) != '%PDF-') return null;
    return file;
  }

  static Future<File> download(
    String edition, {
    void Function(int received, int? total)? onProgress,
  }) async {
    final url = _urls[edition];
    final name = _files[edition];
    if (url == null || name == null) {
      throw ArgumentError('لا يوجد ملف PDF لهذه الطبعة.');
    }
    final directory = await _directory();
    final target = File('${directory.path}/$name');
    final temp = File('${target.path}.part');
    if (await temp.exists()) await temp.delete();

    final client = http.Client();
    try {
      final response = await client.send(http.Request('GET', Uri.parse(url)));
      if (response.statusCode != 200) {
        throw HttpException('فشل المصدر (HTTP ${response.statusCode})');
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
        throw const FormatException('المصدر لم يُرجع ملف مصحف PDF صالحاً.');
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
