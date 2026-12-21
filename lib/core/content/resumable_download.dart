import 'dart:io';

import 'package:http/http.dart' as http;

typedef ResumableProgress = void Function(int received, int? total);

/// تنزيل ملف كبير مع إعادة المحاولة واستئناف الجزء المنزّل عند انقطاع الاتصال.
/// يترك الملف الجزئي [temp] في مكانه عند الفشل ليُستكمل في المحاولة التالية.
/// التحقق من سلامة الملف النهائي مسؤولية المستدعي (بصمة أو عدد سجلات).
class ResumableDownload {
  ResumableDownload._();

  static Future<void> fetch(
    Uri uri,
    File temp, {
    ResumableProgress? onProgress,
    int attempts = 5,
    Duration idleTimeout = const Duration(seconds: 60),
  }) async {
    final client = http.Client();
    Object? lastError;
    try {
      for (var attempt = 1; attempt <= attempts; attempt++) {
        try {
          await _once(client, uri, temp, onProgress, idleTimeout);
          return;
        } on SocketException catch (error) {
          // DNS lookup failures are not transient HTTP failures. Preserve the
          // partial file and stop retrying until connectivity is restored.
          lastError = error;
          break;
        } catch (error) {
          lastError = error;
          if (attempt < attempts) {
            await Future<void>.delayed(Duration(seconds: attempt * 2));
          }
        }
      }
    } finally {
      client.close();
    }
    if (lastError is SocketException) {
      throw HttpException(
        'تعذر الوصول إلى خادم التنزيل (' + uri.host + ') بسبب مشكلة DNS أو اتصال '
        'بالشبكة. جرّب تغيير الشبكة أو تفعيل DNS خاص موثوق، ثم أعد المحاولة. '
        'لم يُحذف الملف الجزئي وسيُستكمل التنزيل عند عودة الاتصال. '
        'التفاصيل: $lastError',
      );
    }
    throw HttpException(
      'تعذر إكمال التنزيل. تحقق من الاتصال ثم أعد المحاولة وسيكمل من حيث '
      'توقف. آخر خطأ: $lastError',
    );
  }

  static Future<void> _once(
    http.Client client,
    Uri uri,
    File temp,
    ResumableProgress? onProgress,
    Duration idleTimeout,
  ) async {
    var existing = await temp.exists() ? await temp.length() : 0;
    final request = http.Request('GET', uri)
      ..headers['User-Agent'] = 'Qurani Android App'
      ..headers['Accept-Encoding'] = 'identity';
    if (existing > 0) request.headers['Range'] = 'bytes=$existing-';

    final response = await client.send(request).timeout(idleTimeout);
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
      // الجزء المحفوظ لا يطابق الخادم: نبدأ من جديد في المحاولة التالية.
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
      await for (final chunk in response.stream.timeout(idleTimeout)) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    if (total != null && received != total) {
      throw const FormatException('انقطع التنزيل قبل اكتماله.');
    }
  }
}
