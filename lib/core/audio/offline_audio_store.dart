import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../content/resumable_download.dart';

typedef AudioDownloadProgress = void Function(int received, int? total);

/// Stores individual Hafs surah recordings in app-private storage.
class OfflineAudioStore {
  OfflineAudioStore._();

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/qurani_audio');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  static String _safeCode(String code) {
    final safe = code.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    if (safe.isEmpty) throw ArgumentError.value(code, 'code');
    return safe;
  }

  static Future<File> fileFor({
    required String recitationCode,
    required int surah,
  }) async {
    if (surah < 1 || surah > 114) {
      throw RangeError.range(surah, 1, 114, 'surah');
    }
    final directory = await _directory();
    return File('${directory.path}/${_safeCode(recitationCode)}_${surah.toString().padLeft(3, '0')}.mp3');
  }

  static Future<bool> isDownloaded({
    required String recitationCode,
    required int surah,
  }) async {
    final file = await fileFor(recitationCode: recitationCode, surah: surah);
    return await file.exists() && await file.length() > 1024;
  }

  static Future<void> delete({
    required String recitationCode,
    required int surah,
  }) async {
    final file = await fileFor(recitationCode: recitationCode, surah: surah);
    final partial = File('${file.path}.part');
    if (await file.exists()) await file.delete();
    if (await partial.exists()) await partial.delete();
  }

  static Future<void> download({
    required String recitationCode,
    required int surah,
    required String url,
    AudioDownloadProgress? onProgress,
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('رابط ملف التلاوة غير آمن أو غير صالح.');
    }
    final target = await fileFor(recitationCode: recitationCode, surah: surah);
    if (await target.exists() && await target.length() > 1024) return;

    final partial = File('${target.path}.part');
    await ResumableDownload.fetch(uri, partial, onProgress: onProgress);
    final length = await partial.length();
    if (length <= 1024) {
      throw const FormatException('ملف التلاوة الذي تم تنزيله فارغ أو غير مكتمل.');
    }
    if (await target.exists()) await target.delete();
    await partial.rename(target.path);
  }

  static Future<int> downloadedFilesCount() async {
    final directory = await _directory();
    if (!await directory.exists()) return 0;
    var count = 0;
    await for (final entity in directory.list()) {
      if (entity is File && entity.path.endsWith('.mp3') && await entity.length() > 1024) {
        count++;
      }
    }
    return count;
  }

  static Future<int> totalSizeBytes() async {
    final directory = await _directory();
    if (!await directory.exists()) return 0;
    var total = 0;
    await for (final entity in directory.list()) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  static Future<void> clearAll() async {
    final directory = await _directory();
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }
}
