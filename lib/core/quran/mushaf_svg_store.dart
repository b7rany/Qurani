import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

typedef MushafSvgProgress = void Function(int completed, int total);

/// نتيجة اختبار مصدر تنزيل واحد.
class MushafMirrorStatus {
  const MushafMirrorStatus(this.host, this.ok, this.millis, [this.error]);
  final String host;
  final bool ok;
  final int millis;
  final String? error;
}

/// مخزن صفحات مصحف المدينة (604 صفحة SVG) للقراءة دون إنترنت.
///
/// التنزيل الأساسي صفحةً بصفحة من عدة مرايا CDN مثبّتة على نسخة (commit) محددة،
/// فإذا تعذّر مصدر انتقل التطبيق تلقائياً إلى التالي.
class MushafSvgStore {
  MushafSvgStore._();

  static const int pageCount = 604;
  static const String sourceRepo = 'yaqiin/quran-svg';
  static const String sourceCommit = 'e9ab8cb61192d6fcf0260a5eed8c8bc42078e5ab';

  /// عدد الصفحات المتزامنة. قيمة معتدلة تحمي الذاكرة والشبكة الضعيفة.
  static const int _concurrency = 6;

  static const List<int> _partStarts = [1, 101, 201, 301, 401, 501];
  static const List<int> _partEnds = [100, 200, 300, 400, 500, 604];

  /// قوالب روابط الصفحات؛ `{p}` تُستبدل برقم الصفحة بثلاث خانات (001..604).
  /// تمت إزالة github.com و raw.githubusercontent.com لأنها قد تكون محجوبة.
  static const List<String> _pageMirrors = [
    'https://cdn.jsdelivr.net/gh/$sourceRepo@$sourceCommit/hafs/{p}.svg',
    'https://fastly.jsdelivr.net/gh/$sourceRepo@$sourceCommit/hafs/{p}.svg',
    'https://gcore.jsdelivr.net/gh/$sourceRepo@$sourceCommit/hafs/{p}.svg',
    'https://testingcf.jsdelivr.net/gh/$sourceRepo@$sourceCommit/hafs/{p}.svg',
    'https://cdn.statically.io/gh/$sourceRepo/$sourceCommit/hafs/{p}.svg',
  ];

  /// آخر مرآة نجحت؛ تُجرَّب أولاً في الصفحات التالية لتسريع التنزيل.
  static int _preferredMirror = 0;

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/qurani_library/mushaf_svg/hafs');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<Directory> _downloadsDirectory() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/qurani_library/mushaf_svg/downloads');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static File _pageFile(Directory dir, int page) =>
      File('${dir.path}/$page.svg');

  static String _pageName(int page) => page.toString().padLeft(3, '0');

  static Future<bool> _validSvg(File file) async {
    if (!await file.exists()) return false;
    final length = await file.length();
    if (length < 10000) return false;
    try {
      final headBytes = await file.openRead(0, 2048).fold<List<int>>(
        <int>[], (bytes, chunk) => bytes..addAll(chunk),
      );
      final head = utf8.decode(headBytes, allowMalformed: true);
      if (!head.contains('<svg')) return false;
      final tailStart = length > 2048 ? length - 2048 : 0;
      final tailBytes = await file.openRead(tailStart).fold<List<int>>(
        <int>[], (bytes, chunk) => bytes..addAll(chunk),
      );
      return utf8.decode(tailBytes, allowMalformed: true).contains('</svg>');
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isPageReady(int page) async {
    if (page < 1 || page > pageCount) return false;
    final dir = await _directory();
    return _validSvg(_pageFile(dir, page));
  }

  static Future<File?> pageFile(int page) async {
    if (!await isPageReady(page)) return null;
    final dir = await _directory();
    return _pageFile(dir, page);
  }

  static Future<int> completedPagesInRange(int startPage, int endPage) async {
    _validateRange(startPage, endPage);
    final dir = await _directory();
    var count = 0;
    for (var page = startPage; page <= endPage; page++) {
      if (await _validSvg(_pageFile(dir, page))) count++;
    }
    return count;
  }

  static Future<int> completedPages() =>
      completedPagesInRange(1, pageCount);

  static Future<bool> isReady() async =>
      await completedPages() == pageCount;

  static void _validateRange(int startPage, int endPage) {
    if (startPage < 1 || endPage > pageCount || startPage > endPage) {
      throw RangeError('Invalid Mushaf page range: $startPage-$endPage');
    }
  }

  /// اختبار سريع لكل مصادر التنزيل (يجلب أول 1 كيلوبايت من الصفحة 001).
  static Future<List<MushafMirrorStatus>> testMirrors() async {
    final client = http.Client();
    try {
      final results = await Future.wait(_pageMirrors.map((template) async {
        final uri = Uri.parse(template.replaceAll('{p}', '001'));
        final watch = Stopwatch()..start();
        try {
          final response = await client
              .get(uri, headers: const {
                'User-Agent': 'Qurani Android App',
                'Range': 'bytes=0-1023',
              })
              .timeout(const Duration(seconds: 12));
          final ok = (response.statusCode == 200 || response.statusCode == 206) &&
              utf8
                  .decode(response.bodyBytes, allowMalformed: true)
                  .contains('<svg');
          return MushafMirrorStatus(uri.host, ok, watch.elapsedMilliseconds,
              ok ? null : 'HTTP ${response.statusCode}');
        } catch (error) {
          return MushafMirrorStatus(
              uri.host, false, watch.elapsedMilliseconds, error.toString());
        }
      }));
      return results;
    } finally {
      client.close();
    }
  }

  /// تنزيل صفحة واحدة مع التنقل بين المرايا حتى تنجح إحداها.
  static Future<void> _downloadPage(
    http.Client client,
    Directory dir,
    int page,
  ) async {
    final target = _pageFile(dir, page);
    final temp = File('${target.path}.part');
    Object? lastError;
    for (var step = 0; step < _pageMirrors.length; step++) {
      final index = (_preferredMirror + step) % _pageMirrors.length;
      final uri =
          Uri.parse(_pageMirrors[index].replaceAll('{p}', _pageName(page)));
      try {
        final response = await client
            .get(uri, headers: const {'User-Agent': 'Qurani Android App'})
            .timeout(const Duration(seconds: 60));
        if (response.statusCode != 200) {
          throw HttpException('HTTP ${response.statusCode} (${uri.host})');
        }
        await temp.writeAsBytes(response.bodyBytes, flush: true);
        if (!await _validSvg(temp)) {
          throw FormatException('صفحة غير صالحة من ${uri.host}');
        }
        if (await target.exists()) await target.delete();
        await temp.rename(target.path);
        _preferredMirror = index;
        return;
      } catch (error) {
        lastError = error;
        if (await temp.exists()) await temp.delete();
        if (error is SocketException) {
          await Future.delayed(const Duration(milliseconds: 300));
        }
      }
    }
    throw HttpException('تعذر تنزيل الصفحة $page من كل المصادر: $lastError');
  }

  /// تنزيل نطاق صفحات (1–604) بالتوازي مع الاستكمال: لا يُعاد ما نُزّل سابقاً.
  static Future<void> downloadRange({
    required int startPage,
    required int endPage,
    MushafSvgProgress? onProgress,
  }) async {
    _validateRange(startPage, endPage);
    final dir = await _directory();
    final total = endPage - startPage + 1;
    final missing = <int>[];
    var done = 0;
    for (var page = startPage; page <= endPage; page++) {
      if (await _validSvg(_pageFile(dir, page))) {
        done++;
      } else {
        missing.add(page);
      }
    }
    onProgress?.call(done, total);
    if (missing.isEmpty) {
      await _writeCompletionMarkerIfReady(dir);
      return;
    }

    final client = http.Client();
    final failed = <int>[];
    Object? lastError;
    var cursor = 0;

    Future<void> worker() async {
      while (cursor < missing.length) {
        final page = missing[cursor++];
        try {
          await _downloadPage(client, dir, page);
          done++;
          onProgress?.call(done, total);
        } catch (error) {
          failed.add(page);
          lastError = error;
        }
      }
    }

    try {
      await Future.wait([for (var i = 0; i < _concurrency; i++) worker()]);
    } finally {
      client.close();
    }

    final after = await completedPagesInRange(startPage, endPage);
    onProgress?.call(after, total);
    await _writeCompletionMarkerIfReady(dir);
    if (after < total) {
      throw HttpException(
        'تعذر تنزيل ${total - after} صفحة. تحقق من الاتصال أو غيّر الشبكة '
        'ثم اضغط تنزيل للاستكمال من حيث توقفت. التفاصيل: $lastError',
      );
    }
  }

  /// تنزيل أحد الأجزاء الستة (1–6).
  static Future<void> downloadPart(
    int part, {
    MushafSvgProgress? onProgress,
  }) {
    if (part < 1 || part > _partStarts.length) {
      throw RangeError('Invalid Mushaf part: $part');
    }
    return downloadRange(
      startPage: _partStarts[part - 1],
      endPage: _partEnds[part - 1],
      onProgress: onProgress,
    );
  }

  /// للتوافق مع الشاشات الحالية.
  static Future<void> download({MushafSvgProgress? onProgress}) =>
      downloadRange(startPage: 1, endPage: pageCount, onProgress: onProgress);

  static Future<void> downloadAllParts({MushafSvgProgress? onProgress}) =>
      download(onProgress: onProgress);

  /// يحذف الصفحات المنزّلة لتحرير المساحة.
  static Future<void> deleteAll() async {
    final dir = await _directory();
    if (await dir.exists()) await dir.delete(recursive: true);
    final downloads = await _downloadsDirectory();
    if (await downloads.exists()) await downloads.delete(recursive: true);
  }

  static Future<void> _writeCompletionMarkerIfReady(Directory dir) async {
    final allComplete = await completedPagesInRange(1, pageCount) == pageCount;
    final marker = File('${dir.path}/.complete');
    if (allComplete) {
      await marker.writeAsString(
        'pages=$pageCount\nsource=$sourceRepo\ncommit=$sourceCommit\n',
        flush: true,
      );
    } else if (await marker.exists()) {
      await marker.delete();
    }
  }
}