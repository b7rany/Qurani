import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

class MushafPdfStore {
  MushafPdfStore._();

  static const _files = <String, String>{
    'مصحف المدينة': 'hafs_madinah_1440.pdf',
  };

  // Try the high-quality edition first, then the publisher's archived
  // 604-page Hafs pocket edition if the large Archive.org file fails.
  static const _urls = <String, List<String>>{
    'مصحف المدينة': [
      'https://archive.org/download/quran-pdf-mushaf-madinah-hafs-1440/مصحف%20المدينة%20النبوية%201440-%20الحجم%20الوسط-%20جودة%20عالية.pdf',
      'https://web.archive.org/web/20250420131717id_/https://qurancomplex.gov.sa/wp-content/uploads/isdarat/hafs/jaib.pdf',
    ],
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

  static Future<bool> _isCompletePdf(File file) async {
    if (!await file.exists() || await file.length() < 1024) return false;
    try {
      final header = await file.openRead(0, 5).fold<List<int>>(
        <int>[],
        (bytes, chunk) => bytes..addAll(chunk),
      );
      if (String.fromCharCodes(header) != '%PDF-') return false;

      final document = await PdfDocument.openFile(file.path);
      try {
        return document.pagesCount == 604;
      } finally {
        await document.close();
      }
    } catch (_) {
      return false;
    }
  }

  static Future<File?> existingFile(String edition) async {
    final name = _files[edition];
    if (name == null) return null;
    final file = File('${(await _directory()).path}/$name');
    return await _isCompletePdf(file) ? file : null;
  }

  static Future<File> download(
    String edition, {
    void Function(int received, int? total)? onProgress,
  }) async {
    final urls = _urls[edition];
    final name = _files[edition];
    if (urls == null || name == null) {
      throw ArgumentError('لا يوجد ملف PDF لهذه الطبعة.');
    }

    final directory = await _directory();
    final target = File('${directory.path}/$name');
    final client = http.Client();
    Object? lastError;

    try {
      for (var index = 0; index < urls.length; index++) {
        final temp = File('${target.path}.$index.part');
        if (await temp.exists()) await temp.delete();

        try {
          final request = http.Request('GET', Uri.parse(urls[index]))
            ..headers['User-Agent'] = 'Qurani Android App'
            ..headers['Accept'] = 'application/pdf,*/*';
          final response = await client.send(request).timeout(
            const Duration(minutes: 3),
          );

          if (response.statusCode != 200) {
            await response.stream.drain<void>();
            throw HttpException('المصدر ${index + 1}: HTTP ${response.statusCode}');
          }

          final total = response.contentLength;
          var received = 0;
          final sink = temp.openWrite();
          try {
            await for (final chunk in response.stream.timeout(
              const Duration(minutes: 3),
            )) {
              sink.add(chunk);
              received += chunk.length;
              onProgress?.call(received, total);
            }
            await sink.flush();
          } finally {
            await sink.close();
          }

          if (total != null && received != total) {
            throw const FormatException('انقطع تنزيل ملف المصحف قبل اكتماله.');
          }
          if (!await _isCompletePdf(temp)) {
            throw const FormatException(
              'الملف الذي وصل ليس مصحفاً كاملاً من 604 صفحات.',
            );
          }

          if (await target.exists()) await target.delete();
          await temp.rename(target.path);
          return target;
        } catch (error) {
          lastError = error;
          if (await temp.exists()) await temp.delete();
        }
      }
      throw HttpException(
        'فشل تنزيل مصحف المدينة من المصدرين. آخر خطأ: $lastError',
      );
    } finally {
      client.close();
    }
  }
}
