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
class MushafSvgStore {
  MushafSvgStore._();

  static const int pageCount = 604;
  static const String sourceRepo = 'yaqiin/quran-svg';
  static const String sourceCommit = 'e9ab8cb61192d6fcf0260a5eed8c8bc42078e5ab';
  static const int _concurrency = 6;

  static const List<int> _partStarts = [1, 101, 201, 301, 401, 501];
  static const List<int> _partEnds = [100, 200, 300, 400, 500, 604];

  /// قوالب روابط الصفحات؛ {p} تُستبدل برقم الصفحة (001..604).
  static const List<String> _pageMirrors = [
    'https://cdn.jsdelivr.net/gh/$sourceRepo@$sourceCommit/hafs/{p}.svg',
    'https://fastly.jsdelivr.net/gh/$sourceRepo@$sourceCommit/hafs/{p}.svg',
    'https://gcore.jsdelivr.net/gh/$sourceRepo@$sourceCommit/hafs/{p}.svg',
    'https://testingcf.jsdelivr.net/gh/$sourceRepo@$sourceCommit/hafs/{p}.svg',
    'https://raw.githubusercontent.com/$sourceRepo/$sourceCommit/hafs/{p}.svg',
    'https://cdn.statically.io/gh/$sourceRepo/$sourceCommit/hafs/{p}.svg',
  ];

  static int _preferredMirror = 0;

  // ---------------------------------------------------------
  // DNS احتياطي عبر Google DNS-over-HTTPS (يتجاوز DNS النظام)
  // ---------------------------------------------------------
  static Future<String?> _resolveViaDoH(String host) async {
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 10);
      final uri = Uri.parse('https://dns.google/resolve?name=$host&type=A');
      final req = await client.getUrl(uri);
      req.headers.set('accept', 'application/json');
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        client.close();
        return null;
      }
      final body = await res.transform(utf8.decoder).join();
      client.close();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final answers = json['Answer'] as List<dynamic>?;
      if (answers == null || answers.isEmpty) return null;
      for (final a in answers) {
        final data = (a as Map<String, dynamic>)['data'] as String?;
        if (data != null && data.contains('.')) return data;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// عميل HTTP مخصص يحاول DNS النظام أولاً، وإذا فشل يستخدم DoH.
  static HttpClient _createResilientClient() {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..idleTimeout = const Duration(seconds: 20);

    client.connectionFactory = (Uri uri, String? proxyHost, int? proxyPort) async {
      Socket socket;
      try {
        // جرّب النظام أولاً
        final addresses = await InternetAddress.lookup(uri.host)
            .timeout(const Duration(seconds: 8));
        if (addresses.isEmpty) throw const SocketException('No address');
        socket = await Socket.connect(addresses.first, uri.port,
            timeout: const Duration(seconds: 12));
      } catch (_) {
        // فشل DNS النظام -> استخدم DoH
        final ip = await _resolveViaDoH(uri.host);
        if (ip == null) {
          throw SocketException('Failed host lookup: ${uri.host}');
        }
        socket = await Socket.connect(InternetAddress(ip), uri.port,
            timeout: const Duration(seconds: 12));
      }
      return ConnectionTask.fromSocket(Future.value(socket), () {});
    };

    return client;
  }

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

  static File _pageFile(Directory dir, int page) => File('${dir.path}/$page.svg');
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

  static Future<int> completedPages() => completedPagesInRange(1, pageCount);
  static Future<bool> isReady() async => await completedPages() == pageCount;

  static void _validateRange(int startPage, int endPage) {
    if (startPage < 1 || endPage > pageCount || startPage > endPage) {
      throw RangeError('Invalid Mushaf page range: $startPage-$endPage');
    }
  }

  /// اختبار سريع لكل مصادر التنزيل.
  static Future<List<MushafMirrorStatus>> testMirrors() async {
    final results = <MushafMirrorStatus>[];
    for (final template in _pageMirrors) {
      final uri = Uri.parse(template.replaceAll('{p}', '001'));
      final watch = Stopwatch()..start();
      final client = _createResilientClient();
      try {
        final req = await client.getUrl(uri).timeout(const Duration(seconds: 10));
        req.headers.set('User-Agent', 'Qurani Android App');
        req.headers.set('Range', 'bytes=0-1023');
        final res = await req.close().timeout(const Duration(seconds: 10));
        final body = await res.transform(utf8.decoder).join();
        final ok = (res.statusCode == 200 || res.statusCode == 206) && body.contains('<svg');
        results.add(MushafMirrorStatus(
            uri.host, ok, watch.elapsedMilliseconds, ok ? null : 'HTTP ${res.statusCode}'));
      } catch (e) {
        results.add(MushafMirrorStatus(uri.host, false, watch.elapsedMilliseconds, e.toString()));
      } finally {
        client.close();
      }
    }
    return results;
  }

  /// تنزيل صفحة واحدة مع إعادة المحاولة والتنقل بين المرايا.
  static Future<void> _downloadPage(Directory dir, int page) async {
    final target = _pageFile(dir, page);
    final temp = File('${target.path}.part');
    Object? lastError;

    for (var step = 0; step < _pageMirrors.length; step++) {
      final index = (_preferredMirror + step) % _pageMirrors.length;
      final uri = Uri.parse(_pageMirrors[index].replaceAll('{p}', _pageName(page)));

      for (var attempt = 0; attempt < 2; attempt++) {
        final client = _createResilientClient();
        try {
          final req = await client.getUrl(uri).timeout(const Duration(seconds: 20));
          req.headers.set('User-Agent', 'Qurani Android App');
          final res = await req.close().timeout(const Duration(seconds: 45));
          if (res.statusCode != 200) {
            throw HttpException('HTTP ${res.statusCode} (${uri.host})');
          }
          final bytes = await res.fold<List<int>>(<int>[], (p, e) => p..addAll(e));
          await temp.writeAsBytes(bytes, flush: true);
          if (!await _validSvg(temp)) {
            throw FormatException('صفحة غير صالحة من ${uri.host}');
          }
          if (await target.exists()) await target.delete();
          await temp.rename(target.path);
          _preferredMirror = index;
          client.close();
          return;
        } catch (error) {
          lastError = error;
          client.close();
          if (await temp.exists()) await temp.delete();
          await Future.delayed(Duration(milliseconds: 400 * (attempt + 1)));
        }
      }
    }
    throw HttpException('تعذر تنزيل الصفحة $page من كل المصادر: $lastError');
  }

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

    final failed = <int>[];
    Object? lastError;
    var cursor = 0;

    Future<void> worker() async {
      while (cursor < missing.length) {
        final page = missing[cursor++];
        try {
          await _downloadPage(dir, page);
          done++;
          onProgress?.call(done, total);
        } catch (error) {
          failed.add(page);
          lastError = error;
        }
      }
    }

    await Future.wait([for (var i = 0; i < _concurrency; i++) worker()]);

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

  static Future<void> downloadPart(int part, {MushafSvgProgress? onProgress}) {
    if (part < 1 || part > _partStarts.length) {
      throw RangeError('Invalid Mushaf part: $part');
    }
    return downloadRange(
        startPage: _partStarts[part - 1],
        endPage: _partEnds[part - 1],
        onProgress: onProgress);
  }

  static Future<void> download({MushafSvgProgress? onProgress}) =>
      downloadRange(startPage: 1, endPage: pageCount, onProgress: onProgress);

  static Future<void> downloadAllParts({MushafSvgProgress? onProgress}) =>
      download(onProgress: onProgress);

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