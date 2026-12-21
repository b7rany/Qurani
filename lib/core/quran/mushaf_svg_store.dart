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
    if (!await file.exists() || await file.length() < 10000) return false;
    try {
      final sample = await file.openRead(0, 2048).fold<List<int>>(
        <int>[], (bytes, chunk) => bytes..addAll(chunk),
      );
      final head = utf8.decode(sample, allowMalformed: true);
      if (!head.contains('<svg')) return false;
      final tail = await file.openRead(
        (await file.length() - 2048).clamp(0, await file.length()).toInt(),
      ).fold<List<int>>(<int>[], (bytes, chunk) => bytes..addAll(chunk));
      return utf8.decode(tail, allowMalformed: true).contains('</svg>');
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isPageReady(int page) async {
    if (page < 1 || page > pageCount) return false;
    return _validSvg(_pageFile(await _directory(), page));
  }

  static Future<File?> pageFile(int page) async {
    if (!await isPageReady(page)) return null;
    return _pageFile(await _directory(), page);
  }

  static Future<int> completedPages() async {
    final dir = await _directory();
    var count = 0;
    for (var page = 1; page <= pageCount; page++) {
      if (await _validSvg(_pageFile(dir, page))) count++;
    }
    return count;
  }

  static Future<bool> isReady() async =>
      await completedPages() == pageCount;

  /// Downloads missing pages only. Each page has its own resumable .part file.
  static Future<void> download({MushafSvgProgress? onProgress}) async {
    final dir = await _directory();
    final missing = <int>[];
    var completed = 0;
    for (var page = 1; page <= pageCount; page++) {
      if (await _validSvg(_pageFile(dir, page))) {
        completed++;
      } else {
        missing.add(page);
      }
    }
    onProgress?.call(completed, pageCount);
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
          onProgress?.call(completed, pageCount);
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
        'تعذر تنزيل الصفحة كاملة. اكتمل $completed من $pageCount صفحة. '
        'أعد المحاولة وسيُستكمل تنزيل الصفحات الناقصة. ($firstError)',
      );
    }
    if (completed != pageCount) {
      throw StateError('Only $completed of $pageCount SVG pages are valid.');
    }
    await File('${dir.path}/.complete').writeAsString(
      'pages=$pageCount\nsource=yaqiin/quran-svg\ncommit=$sourceCommit\n',
      flush: true,
    );
  }
}
