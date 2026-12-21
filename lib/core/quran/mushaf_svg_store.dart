import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../content/resumable_download.dart';

typedef MushafSvgProgress = void Function(int completed, int total);

/// Local cache for the 604 Madinah Mushaf pages supplied as SVG files.
class MushafSvgStore {
  MushafSvgStore._();

  static const int pageCount = 604;
  static const int _parallelDownloads = 4;
  static const String sourceCommit = 'e9ab8cb61192d6fcf0260a5eed8c8bc42078e5ab';
  static const String _baseUrl =
      'https://raw.githubusercontent.com/yaqiin/quran-svg/$sourceCommit/hafs';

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

  /// Downloads only the requested range. Completed pages are never downloaded
  /// again; incomplete .part files are resumed when the server supports Range.
  static Future<void> downloadRange({
    required int startPage,
    required int endPage,
    MushafSvgProgress? onProgress,
  }) async {
    _validateRange(startPage, endPage);
    final dir = await _directory();
    final rangeTotal = endPage - startPage + 1;
    final missing = <int>[];
    var completed = 0;

    for (var page = startPage; page <= endPage; page++) {
      if (await _validSvg(_pageFile(dir, page))) {
        completed++;
      } else {
        missing.add(page);
      }
    }
    onProgress?.call(completed, rangeTotal);
    if (missing.isEmpty) {
      await _writeCompletionMarkerIfReady(dir);
      return;
    }

    var next = 0;
    Object? firstError;

    Future<void> worker() async {
      while (true) {
        if (firstError != null) return;
        final index = next++;
        if (index >= missing.length) return;
        final page = missing[index];
        final target = _pageFile(dir, page);
        final part = File('${target.path}.part');
        try {
          await ResumableDownload.fetch(
            Uri.parse('$_baseUrl/${page.toString().padLeft(3, '0')}.svg'),
            part,
            attempts: 5,
          );
          if (!await _validSvg(part)) {
            if (await part.exists()) await part.delete();
            throw FormatException('Invalid SVG page $page');
          }
          if (await target.exists()) await target.delete();
          await part.rename(target.path);
          completed++;
          onProgress?.call(completed, rangeTotal);
        } catch (error) {
          firstError ??= error;
        }
      }
    }

    await Future.wait(
      List<Future<void>>.generate(_parallelDownloads, (_) => worker()),
    );

    if (firstError != null) {
      throw HttpException(
        'تعذر تنزيل صفحات الجزء $startPage-$endPage. '
        'اكتمل $completed من $rangeTotal صفحة في هذا الجزء. '
        'أعد المحاولة وسيُستكمل من الصفحات والبيانات الجزئية المحفوظة. '
        '($firstError)',
      );
    }
    if (completed != rangeTotal) {
      throw StateError('Only $completed of $rangeTotal pages are valid.');
    }
    await _writeCompletionMarkerIfReady(dir);
  }

  /// Compatibility entry point for the complete 604-page download.
  static Future<void> download({MushafSvgProgress? onProgress}) =>
      downloadRange(
        startPage: 1,
        endPage: pageCount,
        onProgress: onProgress,
      );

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
