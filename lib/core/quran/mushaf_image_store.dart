import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// تنزيل صفحات مصحف المدينة حفص 1405هـ عند الطلب، وحفظها محلياً.
class MushafImageStore {
  MushafImageStore._();
  static const int pageCount = 604;
  static const String edition = 'مصحف المدينة — حفص 1405هـ';
  static const String sourceVersion = 'v3.0.1';
  static const String _baseUrl = 'https://cdn.quran.ws/svg/pages/$sourceVersion/hafs-kfgqpc-1405';
  static final ValueNotifier<String> status = ValueNotifier<String>('');
  static Future<void>? _running;

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    return Directory('${root.path}/qurani_library/mushaf_images_hafs_1405');
  }
  static String _name(int page) => '${page.toString().padLeft(3, '0')}.svg';
  static void _validatePage(int page) {
    if (page < 1 || page > pageCount) throw RangeError.range(page, 1, pageCount, 'page');
  }
  static Future<File> pageFile(int page) async {
    _validatePage(page);
    return File('${(await _directory()).path}/${_name(page)}');
  }
  static Future<bool> hasPage(int page) async => _isValidSvg(await pageFile(page), page);

  static Future<int> completedPages() async {
    final dir = await _directory();
    if (!await dir.exists()) return 0;
    var count = 0;
    for (var page = 1; page <= pageCount; page++) {
      if (await File('${dir.path}/${_name(page)}').exists()) count++;
    }
    return count;
  }
  static Future<bool> isReady() async => await completedPages() == pageCount &&
      await File('${(await _directory()).path}/.complete').exists();

  static Future<int> totalSizeBytes() async {
    final dir = await _directory();
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.svg')) total += await entity.length();
    }
    return total;
  }

  static Future<void> downloadPage(int page, {void Function(double)? onProgress}) async {
    _validatePage(page);
    final running = _running;
    if (running != null) { await running; return; }
    final dir = await _directory();
    await dir.create(recursive: true);
    final file = File('${dir.path}/${_name(page)}');
    if (await file.exists() && await _isValidSvg(file, page)) {
      onProgress?.call(1);
      return;
    }
    if (await file.exists()) await file.delete();
    status.value = 'جارٍ تنزيل الصفحة $page من $pageCount';
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      await _downloadOne(client, page, dir);
      status.value = 'تم تنزيل الصفحة $page';
      onProgress?.call(1);
    } finally {
      client.close(force: true);
    }
  }

  /// تنزيل الصفحات الـ604 بأربع اتصالات متوازية. الصفحات الموجودة لا تُعاد.
  static Future<void> download({void Function(double)? onProgress}) {
    return _running ??= _downloadAll(onProgress).whenComplete(() { _running = null; });
  }

  static Future<void> _downloadAll(void Function(double)? onProgress) async {
    final dir = await _directory();
    await dir.create(recursive: true);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    var completed = 0;
    var nextPage = 1;
    Object? firstError;
    status.value = 'التحقق من صفحات المصحف الموجودة…';

    Future<void> worker() async {
      while (firstError == null) {
        final page = nextPage++;
        if (page > pageCount) return;
        try {
          final target = File('${dir.path}/${_name(page)}');
          if (!await target.exists() || !await _isValidSvg(target, page)) {
            if (await target.exists()) await target.delete();
            await _downloadOne(client, page, dir);
          }
          completed++;
          status.value = 'تم تنزيل ${completed.toString()} من $pageCount صفحة';
          onProgress?.call(completed / pageCount);
        } catch (error) {
          firstError ??= error;
        }
      }
    }

    try {
      await Future.wait(List.generate(4, (_) => worker()));
      if (firstError != null) throw firstError!;
      final count = await completedPages();
      if (count != pageCount) throw StateError('اكتمل تنزيل $count صفحة فقط من أصل $pageCount');
      await File('${dir.path}/.complete').writeAsString('$sourceVersion:$pageCount', flush: true);
      status.value = 'اكتمل تنزيل صفحات المصحف الـ$pageCount';
      onProgress?.call(1);
    } finally {
      client.close(force: true);
    }
  }

  static Future<void> _downloadOne(HttpClient client, int page, Directory dir) async {
    final uri = Uri.parse('$_baseUrl/${_name(page)}');
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 30));
    request.headers.set(HttpHeaders.userAgentHeader, 'Qurani Android App');
    request.headers.set(HttpHeaders.acceptHeader, 'image/svg+xml, application/xml');
    final response = await request.close().timeout(const Duration(seconds: 45));
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException('تعذر تنزيل الصفحة $page (HTTP ${response.statusCode})', uri: uri);
    }
    final part = File('${dir.path}/${_name(page)}.part');
    try {
      final sink = part.openWrite();
      try {
        await sink.addStream(response.timeout(const Duration(seconds: 45)));
        await sink.flush();
      } finally {
        await sink.close();
      }
      if (!await _isValidSvg(part, page)) throw FormatException('ملف الصفحة $page ليس SVG صالحاً أو لا يطابق رقمها');
      final target = File('${dir.path}/${_name(page)}');
      if (await target.exists()) await target.delete();
      await part.rename(target.path);
    } catch (_) {
      if (await part.exists()) await part.delete();
      rethrow;
    }
  }

  static Future<bool> _isValidSvg(File file, int page) async {
    if (!await file.exists() || await file.length() < 500) return false;
    final content = await file.readAsString();
    final pageId = page.toString().padLeft(3, '0');
    final expectedId = 'quran.ws:hafs-kfgqpc-1405-svg:$sourceVersion:$pageId';
    return content.contains('<svg') &&
        content.contains('</svg>') &&
        content.contains(expectedId);
  }

  static Future<void> clearAll() async {
    final running = _running;
    if (running != null) await running;
    final dir = await _directory();
    if (await dir.exists()) await dir.delete(recursive: true);
    status.value = 'تم حذف صفحات المصحف المحفوظة';
  }
}
