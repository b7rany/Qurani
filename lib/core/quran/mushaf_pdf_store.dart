import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

/// ملف صور صفحات المصحف (اختياري). القراءة دون إنترنت تعمل دائماً من نص
/// المصحف المضمّن في التطبيق، وهذا الملف يضيف عرض الصفحات المصوّرة فقط.
class MushafPdfStore {
  MushafPdfStore._();

  /// عدد صفحات المصحف الأساسية. نقبل ملفات فيها صفحات إضافية (غلاف/فهرس).
  static const mushafPages = 604;
  static const _maxExtraPages = 40;
  static const _attemptsPerSource = 4;

  static const _files = <String, String>{
    'مصحف المدينة': 'hafs_madinah_1440.pdf',
  };

  // المصدر الأول عالي الجودة، والثاني نسخة الجيب بـ 604 صفحة.
  static const _urls = <String, List<String>>{
    'مصحف المدينة': [
      'https://archive.org/download/quran-pdf-mushaf-madinah-hafs-1440/%D9%85%D8%B5%D8%AD%D9%81%20%D8%A7%D9%84%D9%85%D8%AF%D9%8A%D9%86%D8%A9%20%D8%A7%D9%84%D9%86%D8%A8%D9%88%D9%8A%D8%A9%201440-%20%D8%A7%D9%84%D8%AD%D8%AC%D9%85%20%D8%A7%D9%84%D9%88%D8%B3%D8%B7-%20%D8%AC%D9%88%D8%AF%D8%A9%20%D8%B9%D8%A7%D9%84%D9%8A%D8%A9.pdf',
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

  static bool _acceptablePageCount(int count) =>
      count >= mushafPages && count <= mushafPages + _maxExtraPages;

  static Future<bool> _hasPdfHeader(File file) async {
    final header = await file.openRead(0, 5).fold<List<int>>(
      <int>[],
      (bytes, chunk) => bytes..addAll(chunk),
    );
    return String.fromCharCodes(header) == '%PDF-';
  }

  static Future<bool> _isCompletePdf(File file) async {
    if (!await file.exists() || await file.length() < 1024) return false;
    try {
      if (!await _hasPdfHeader(file)) return false;
      final document = await PdfDocument.openFile(file.path);
      try {
        return _acceptablePageCount(document.pagesCount);
      } finally {
        await document.close();
      }
    } catch (_) {
      return false;
    }
  }

  static File _marker(File file) => File('${file.path}.ok');

  static Future<void> _writeMarker(File file) async {
    try {
      await _marker(file).writeAsString('${await file.length()}');
    } catch (_) {}
  }

  static Future<bool> _markerMatches(File file) async {
    try {
      final marker = _marker(file);
      if (!await marker.exists()) return false;
      return (await marker.readAsString()).trim() == '${await file.length()}';
    } catch (_) {
      return false;
    }
  }

  /// يعيد الملف إن كان مكتملاً وصالحاً، وإلا null.
  static Future<File?> existingFile(String edition) async {
    final name = _files[edition];
    if (name == null) return null;
    final file = File('${(await _directory()).path}/$name');
    if (!await file.exists()) return null;
    if (await _markerMatches(file)) return file;
    if (await _isCompletePdf(file)) {
      await _writeMarker(file);
      return file;
    }
    return null;
  }

  /// يحذف الملف المنزّل (لإعادة التنزيل أو تحرير المساحة).
  static Future<void> delete(String edition) async {
    final name = _files[edition];
    if (name == null) return;
    final file = File('${(await _directory()).path}/$name');
    if (await file.exists()) await file.delete();
    final marker = _marker(file);
    if (await marker.exists()) await marker.delete();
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
        final uri = Uri.parse(urls[index]);

        for (var attempt = 1; attempt <= _attemptsPerSource; attempt++) {
          try {
            await _fetch(client, uri, temp, onProgress);
            if (!await _isCompletePdf(temp)) {
              if (await temp.exists()) await temp.delete();
              throw const _BadFile(
                'الملف الذي وصل ليس مصحفاً صالحاً (عدد الصفحات غير متوقع).',
              );
            }
            if (await target.exists()) await target.delete();
            await temp.rename(target.path);
            await _writeMarker(target);
            // نظّف أي ملفات جزئية من المصادر الأخرى.
            for (var i = 0; i < urls.length; i++) {
              final other = File('${target.path}.$i.part');
              if (await other.exists()) await other.delete();
            }
            return target;
          } on _BadFile catch (error) {
            // ملف خاطئ: لا فائدة من إعادة المحاولة، جرّب المصدر التالي.
            lastError = error;
            break;
          } catch (error) {
            // انقطاع اتصال أو مهلة: نحتفظ بالجزء المنزّل ونكمل منه.
            lastError = error;
            if (attempt < _attemptsPerSource) {
              await Future<void>.delayed(Duration(seconds: attempt * 2));
            }
          }
        }
      }
      throw HttpException(
        'فشل تنزيل مصحف المدينة. تحقق من الاتصال ثم أعد المحاولة، وسيكمل '
        'التنزيل من حيث توقف. آخر خطأ: $lastError',
      );
    } finally {
      client.close();
    }
  }

  /// ينزّل الملف إلى [temp] ويكمل من الجزء الموجود إن دعم الخادم ذلك.
  static Future<void> _fetch(
    http.Client client,
    Uri uri,
    File temp,
    void Function(int received, int? total)? onProgress,
  ) async {
    var existing = await temp.exists() ? await temp.length() : 0;

    final request = http.Request('GET', uri)
      ..headers['User-Agent'] = 'Qurani Android App'
      ..headers['Accept'] = 'application/pdf,*/*'
      ..headers['Accept-Encoding'] = 'identity';
    if (existing > 0) request.headers['Range'] = 'bytes=$existing-';

    final response = await client.send(request).timeout(
          const Duration(seconds: 60),
        );

    final status = response.statusCode;
    var append = false;
    int? total;
    if (status == 206) {
      append = true;
      final length = response.contentLength;
      total = length == null ? null : existing + length;
    } else if (status == 200) {
      existing = 0;
      total = response.contentLength;
    } else if (status == 416) {
      await response.stream.drain<void>();
      if (await temp.exists()) await temp.delete();
      throw const HttpException('تعذر استئناف التنزيل، سيبدأ من جديد.');
    } else {
      await response.stream.drain<void>();
      throw HttpException('HTTP $status');
    }

    var received = existing;
    onProgress?.call(received, total);
    final sink = temp.openWrite(mode: append ? FileMode.append : FileMode.write);
    try {
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 60),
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
  }
}

class _BadFile implements Exception {
  const _BadFile(this.message);
  final String message;
  @override
  String toString() => message;
}
