import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

import '../content/resumable_download.dart';

typedef MushafSvgProgress = void Function(int completed, int total);

/// Local cache for the 604 Madinah Mushaf pages supplied as SVG files.
class MushafSvgStore {
  MushafSvgStore._();

  static const int pageCount = 604;
  static const String sourceCommit = 'e9ab8cb61192d6fcf0260a5eed8c8bc42078e5ab';

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/qurani_library/mushaf_svg/hafs');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static File _pageFile(Directory dir, int page) =>
      File('${dir.path}/$page.svg');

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

  static const List<List<int>> _downloadParts = [
    [1, 100],
    [101, 200],
    [201, 300],
    [301, 400],
    [401, 500],
    [501, 604],
  ];

  static const String _releaseBase =
      'https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-v1';

  static const List<String> _partSha256 = [
    'd700f20facf75970dfd023b8005d01c9183d060fba8bd188a4b5e6e3b06cd4b4',
    '68a71285956bb6ff8d6e0723ea3ebf78fd6feb249287c4ad123e0d2abcb9263b',
    '9430c525e80b90846fa43ab067ad71d90010f5e8aba366669a1cb9de28fcca19',
    'e632cb066c4cacc7963f5246212409db27c064f8f2d8c2665cc9d168b5e7d117',
    '495bf48a732bc8f42236ceb2883f586453b6c7b77708dd4ebacea11c42c206de',
    '1522c501276bdb3b1458c5be1158e4a5fa996a2735813a3407ec33d295d32b91',
  ];

  /// Downloads a verified ZIP release asset for the requested part, then
  /// extracts SVG pages directly to disk (without loading the 70 MB part into
  /// memory). Each extracted page is validated before it is marked complete.
  static Future<void> downloadRange({
    required int startPage,
    required int endPage,
    MushafSvgProgress? onProgress,
  }) async {
    _validateRange(startPage, endPage);
    final partIndex = _downloadParts.indexWhere(
      (range) => range[0] == startPage && range[1] == endPage,
    );
    if (partIndex < 0) {
      throw ArgumentError(
        'اختر أحد أجزاء المصحف الستة لتنزيله: $startPage-$endPage',
      );
    }

    final dir = await _directory();
    final total = endPage - startPage + 1;
    var completed = await completedPagesInRange(startPage, endPage);
    onProgress?.call(completed, total);
    if (completed == total) {
      await _writeCompletionMarkerIfReady(dir);
      return;
    }

    final partNumber = partIndex + 1;
    final zip = File(
      '${dir.path}/.mushaf-part-$partNumber.zip',
    );
    final zipPart = File('${zip.path}.part');
    final url = Uri.parse(
      '$_releaseBase/qurani-mushaf-hafs-part-$partNumber.zip',
    );

    try {
      await ResumableDownload.fetch(
        url,
        zipPart,
        attempts: 5,
      );
      if (!await zipPart.exists() || await zipPart.length() < 1000) {
        throw const FormatException('ملف الجزء المضغوط فارغ أو غير مكتمل.');
      }
      if (await zip.exists()) await zip.delete();
      await zipPart.rename(zip.path);

      final digest = sha256.convert(await zip.readAsBytes()).toString();
      if (digest != _partSha256[partIndex]) {
        await zip.delete();
        throw FormatException('فشل التحقق من بصمة SHA-256 للجزء $partNumber.');
      }

      final input = InputFileStream(zip.path);
      try {
        final decoded = ZipDecoder().decodeStream(input, verify: true);
        if (decoded.length != total) {
          throw FormatException(
            'عدد صفحات الجزء غير صحيح: ${decoded.length} بدلاً من $total.',
          );
        }
  
        final seen = <int>{};
        for (final entry in decoded) {
          if (!entry.isFile) {
            throw FormatException('عنصر غير متوقع داخل حزمة المصحف: ${entry.name}');
          }
          final match = RegExp(r'^(\d{3})\.svg$').firstMatch(entry.name);
          if (match == null) {
            throw FormatException('اسم صفحة غير صالح داخل الحزمة: ${entry.name}');
          }
          final page = int.parse(match.group(1)!);
          if (page < startPage || page > endPage || !seen.add(page)) {
            throw FormatException('رقم صفحة مكرر أو خارج الجزء: $page');
          }
  
          final target = _pageFile(dir, page);
          if (!await _validSvg(target)) {
            final extracting = File('${target.path}.extracting');
            if (await extracting.exists()) await extracting.delete();
            final output = OutputFileStream(extracting.path);
            try {
              entry.writeContent(output);
            } finally {
              output.closeSync();
            }
            if (!await _validSvg(extracting)) {
              if (await extracting.exists()) await extracting.delete();
              throw FormatException('تعذر التحقق من صفحة المصحف $page.');
            }
            if (await target.exists()) await target.delete();
            await extracting.rename(target.path);
          }
  
          completed = await completedPagesInRange(startPage, endPage);
          onProgress?.call(completed, total);
        }
  
        if (seen.length != total || completed != total) {
          throw StateError('لم تكتمل صفحات الجزء $partNumber.');
        }
  
      } finally {
        input.closeSync();
      }
      await zip.delete();
      await _writeCompletionMarkerIfReady(dir);
    } catch (error) {
      throw HttpException(
        'تعذر تنزيل الجزء $partNumber (الصفحات $startPage–$endPage). '
        'تحقق من الاتصال ثم أعد المحاولة؛ الصفحات المكتملة محفوظة ولن تُنزّل مجدداً. '
        'التفاصيل: $error',
      );
    }
  }

  /// Downloads all six independently published parts in order.
  static Future<void> download({MushafSvgProgress? onProgress}) async {
    var completedBeforePart = 0;
    for (final range in _downloadParts) {
      await downloadRange(
        startPage: range[0],
        endPage: range[1],
        onProgress: (done, total) {
          onProgress?.call(completedBeforePart + done, pageCount);
        },
      );
      completedBeforePart += range[1] - range[0] + 1;
    }
  }

  static Future<void> _writeCompletionMarkerIfReady(Directory dir) async {
    final allComplete = await completedPagesInRange(1, pageCount) == pageCount;
    final marker = File('${dir.path}/.complete');
    if (allComplete) {
      await marker.writeAsString(
        'pages=$pageCount\nsource=yaqiin/quran-svg\ncommit=$sourceCommit\n',
        flush: true,
      );
    } else if (await marker.exists()) {
      await marker.delete();
    }
  }
}
