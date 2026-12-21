import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

import '../content/resumable_download.dart';

typedef MushafSvgProgress = void Function(int completed, int total);

/// Local cache for the 604 Madinah Mushaf pages supplied as verified SVG ZIP parts.
class MushafSvgStore {
  MushafSvgStore._();

  static const int pageCount = 604;
  static const String sourceCommit = 'e9ab8cb61192d6fcf0260a5eed8c8bc42078e5ab';

  static const List<int> _partStarts = [1, 101, 201, 301, 401, 501];
  static const List<int> _partEnds = [100, 200, 300, 400, 500, 604];
  static const List<String> _partUrls = [
    'https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-svg-v2/mushaf-hafs-part-1.zip',
    'https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-svg-v2/mushaf-hafs-part-2.zip',
    'https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-svg-v2/mushaf-hafs-part-3.zip',
    'https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-svg-v2/mushaf-hafs-part-4.zip',
    'https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-svg-v2/mushaf-hafs-part-5.zip',
    'https://github.com/b7rany/Qurani/releases/download/mushaf-hafs-svg-v2/mushaf-hafs-part-6.zip',
  ];
  static const List<String> _partSha256 = [
    'b2fee916e549adfe7b571520adf7c721c8364cee18cfe2114404f6c8750110ef',
    '8897a72b650c954207a828b3a58cd148596956b219a502dabab00f1fdde156b3',
    '1fbf514d227a6ff7995819bdc11f3da46c13e3473e6863afcf17c51603e6927b',
    '048b4a13b0130f30115f3d0d343e9eb3498ce494c69edb6a9b7d5792225f24e6',
    '1ae0528157013064dbdf1ad465b4bc831dc0e99f8a295ff94a095b07e02bafd8',
    '88134cf0a185191e818f5a57a9ef8f11d06b293481b8c884f2efe5221c375bb5',
  ];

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

  /// Downloads one official release ZIP, verifies its SHA-256 and all page names,
  /// then extracts only valid SVG pages into the permanent offline page cache.
  static Future<void> downloadPart(
    int part, {
    MushafSvgProgress? onProgress,
  }) async {
    if (part < 1 || part > _partUrls.length) {
      throw RangeError('Invalid Mushaf part: $part');
    }
    final index = part - 1;
    final start = _partStarts[index];
    final end = _partEnds[index];
    final pagesDir = await _directory();
    final downloadsDir = await _downloadsDirectory();
    final zipFile = File('${downloadsDir.path}/part-$part.zip');
    final completedBefore = await completedPages();
    onProgress?.call(completedBefore, pageCount);

    if (await completedPagesInRange(start, end) == end - start + 1) {
      await _writeCompletionMarkerIfReady(pagesDir);
      return;
    }

    var zipIsValid = false;
    if (await zipFile.exists()) {
      final existing = await zipFile.readAsBytes();
      zipIsValid = sha256.convert(existing).toString() == _partSha256[index];
      if (!zipIsValid) await zipFile.delete();
    }
    if (!zipIsValid) {
      await ResumableDownload.fetch(
        Uri.parse(_partUrls[index]),
        zipFile,
        attempts: 5,
      );
    }

    final zipBytes = await zipFile.readAsBytes();
    final digest = sha256.convert(zipBytes).toString();
    if (digest != _partSha256[index]) {
      await zipFile.delete();
      throw FormatException('فشل التحقق من سلامة ملف الجزء $part (SHA-256).');
    }

    final archive = ZipDecoder().decodeBytes(zipBytes, verify: true);
    final expectedNames = [
      for (var page = start; page <= end; page++)
        '${page.toString().padLeft(3, '0')}.svg',
    ];
    final files = archive.files.where((file) => file.isFile).toList()
      ..sort((a, b) => a.name.split('/').last.compareTo(b.name.split('/').last));
    // Some published ZIPs wrap the SVG pages in a directory. Validate the
    // exact page filenames while allowing a harmless archive folder prefix.
    final actualNames = files.map((file) => file.name.split('/').last).toList();
    if (actualNames.length != expectedNames.length) {
      throw FormatException('عدد صفحات الجزء $part غير مطابق.');
    }
    for (var i = 0; i < expectedNames.length; i++) {
      if (actualNames[i] != expectedNames[i]) {
        throw FormatException('ملف صفحة غير متوقع في الجزء $part: ${actualNames[i]}');
      }
    }

    var completed = await completedPages();
    for (final entry in files) {
      final pageName = entry.name.split('/').last;
      final page = int.parse(pageName.substring(0, 3));
      final target = _pageFile(pagesDir, page);
      if (await _validSvg(target)) continue;
      final bytes = entry.content as List<int>;
      final temporary = File('${target.path}.part');
      await temporary.writeAsBytes(bytes, flush: true);
      if (!await _validSvg(temporary)) {
        if (await temporary.exists()) await temporary.delete();
        throw FormatException('تعذر التحقق من صفحة المصحف $page.');
      }
      if (await target.exists()) await target.delete();
      await temporary.rename(target.path);
      completed++;
      onProgress?.call(completed, pageCount);
    }

    await zipFile.delete();
    await _writeCompletionMarkerIfReady(pagesDir);
    onProgress?.call(await completedPages(), pageCount);
  }

  /// Compatibility API used by the offline library screen. Its six ranges
  /// map exactly to the six verified release ZIPs.
  static Future<void> downloadRange({
    required int startPage,
    required int endPage,
    MushafSvgProgress? onProgress,
  }) async {
    _validateRange(startPage, endPage);
    int? partIndex;
    for (var i = 0; i < _partStarts.length; i++) {
      if (_partStarts[i] == startPage && _partEnds[i] == endPage) {
        partIndex = i;
        break;
      }
    }
    if (partIndex == null) {
      throw ArgumentError('يجب تنزيل أحد أجزاء المصحف الستة المحددة.');
    }
    final before = startPage == 1
        ? 0
        : await completedPagesInRange(1, startPage - 1);
    final after = endPage >= pageCount
        ? 0
        : await completedPagesInRange(endPage + 1, pageCount);
    final outside = before + after;
    await downloadPart(
      partIndex + 1,
      onProgress: (done, total) => onProgress?.call(
        (done - outside).clamp(0, endPage - startPage + 1).toInt(),
        endPage - startPage + 1,
      ),
    );
  }

  /// Compatibility entry point for existing screens.
  static Future<void> download({MushafSvgProgress? onProgress}) =>
      downloadAllParts(onProgress: onProgress);

  /// Downloads all six parts sequentially to avoid memory and connection spikes.
  static Future<void> downloadAllParts({MushafSvgProgress? onProgress}) async {
    for (var part = 1; part <= _partUrls.length; part++) {
      await downloadPart(part, onProgress: onProgress);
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
