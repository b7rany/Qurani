import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class MushafPdfStore {
  MushafPdfStore._();

  static const _files = <String, String>{
    'حفص عن عاصم': 'hafs_madinah_middle.pdf',
    'ورش عن نافع': 'warsh_madinah.pdf',
    'قالون عن نافع': 'qaloon.pdf',
    'شعبة عن عاصم': 'shouba.pdf',
    'السوسي عن أبي عمرو': 'soosi.pdf',
    'الدوري عن أبي عمرو': 'doori.pdf',
  };

  static const _urls = <String, String>{
    'حفص عن عاصم':
        'https://archive.org/download/download-quran-pdf/%D8%A7%D9%84%D9%82%D8%B1%D8%A2%D9%86%20%D8%A7%D9%84%D9%83%D8%B1%D9%8A%D9%85%20-%20%D8%A7%D9%84%D9%85%D8%B5%D8%AD%D9%81%20%D8%A7%D9%84%D9%88%D8%B3%D8%B7.pdf',
    'ورش عن نافع':
        'https://archive.org/download/quran-warsh-pdf/%D9%85%D8%B5%D8%AD%D9%81%20%D8%A7%D9%84%D9%85%D8%AF%D9%8A%D9%86%D8%A9-%D9%88%D8%B1%D8%B4.pdf',
    'قالون عن نافع':
        'https://archive.org/download/quran-qalon/%D9%85%D8%B5%D8%AD%D9%81%20%D9%82%D8%A7%D9%84%D9%88%D9%86.pdf',
    'شعبة عن عاصم':
        'https://archive.org/download/quran-shuba/%D9%85%D8%B5%D8%AD%D9%81%20%D8%B4%D8%B9%D8%A8%D8%A9.pdf',
    'السوسي عن أبي عمرو':
        'https://archive.org/download/quran-mushaf-alsusy/%D9%85%D8%B5%D8%AD%D9%81%20%D8%A7%D9%84%D8%B3%D9%88%D8%B3%D9%8A.pdf',
    'الدوري عن أبي عمرو':
        'https://archive.org/download/quran-dury/%D9%85%D8%B5%D8%AD%D9%81%20%D8%A7%D9%84%D8%AF%D9%88%D8%B1%D9%8A.pdf',
  };

  static bool supports(String riwayah) => _urls.containsKey(riwayah);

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
