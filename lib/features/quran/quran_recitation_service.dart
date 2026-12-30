import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuranReciter {
  const QuranReciter({
    required this.id,
    required this.name,
    required this.subfolder,
    required this.bitrate,
  });

  final int id;
  final String name;
  final String subfolder;
  final String bitrate;

  factory QuranReciter.fromJson(Map<String, dynamic> json) => QuranReciter(
    id: json['id'] as int,
    name: json['name'] as String,
    subfolder: json['subfolder'] as String,
    bitrate: json['bitrate'] as String,
  );
}

typedef RecitationProgress = void Function(int completed, int total);

class QuranRecitationService {
  QuranRecitationService._();

  static Future<Directory> _surahDirectory(QuranReciter reciter, int surah) async {
    final root = await getApplicationSupportDirectory();
    final directory = Directory('${root.path}/recitations/${reciter.subfolder}/${surah.toString().padLeft(3, '0')}');
    await directory.create(recursive: true);
    return directory;
  }

  static String _fileName(int surah, int ayah) =>
      '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  static Uri _audioUri(QuranReciter reciter, int surah, int ayah) => Uri.parse(
    'https://everyayah.com/data/${reciter.subfolder}/${_fileName(surah, ayah)}',
  );

  static String _downloadKey(QuranReciter reciter, int surah) => 'recitation_downloaded_at_${reciter.subfolder}_$surah';

  static Future<bool> isSurahDownloaded(QuranReciter reciter, int surah, int ayahCount) async {
    final prefs = await SharedPreferences.getInstance();
    final downloadedAt = prefs.getInt(_downloadKey(reciter, surah));
    final directory = await _surahDirectory(reciter, surah);
    if (downloadedAt == null || DateTime.now().millisecondsSinceEpoch - downloadedAt > const Duration(days: 7).inMilliseconds) {
      if (await directory.exists()) await directory.delete(recursive: true);
      await prefs.remove(_downloadKey(reciter, surah));
      return false;
    }
    for (var ayah = 1; ayah <= ayahCount; ayah++) {
      if (!await File('${directory.path}/${_fileName(surah, ayah)}').exists()) return false;
    }
    return true;
  }

  static Future<void> downloadSurah({
    required QuranReciter reciter,
    required int surah,
    required int ayahCount,
    required RecitationProgress onProgress,
  }) async {
    final directory = await _surahDirectory(reciter, surah);
    final client = http.Client();
    var completed = 0;
    try {
      for (var ayah = 1; ayah <= ayahCount; ayah++) {
        final file = File('${directory.path}/${_fileName(surah, ayah)}');
        if (!await file.exists()) {
          final response = await client.get(_audioUri(reciter, surah, ayah)).timeout(const Duration(minutes: 2));
          if (response.statusCode != HttpStatus.ok) {
            throw HttpException('تعذر تنزيل الآية $ayah من السورة $surah (HTTP ${response.statusCode}).');
          }
          final temporary = File('${file.path}.part');
          try {
            await temporary.writeAsBytes(response.bodyBytes, flush: true);
            await temporary.rename(file.path);
          } catch (_) {
            if (await temporary.exists()) await temporary.delete();
            rethrow;
          }
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        completed++;
        onProgress(completed, ayahCount);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_downloadKey(reciter, surah), DateTime.now().millisecondsSinceEpoch);
    } finally {
      client.close();
    }
  }

  static Future<List<AudioSource>> audioSources({
    required QuranReciter reciter,
    required int surah,
    required int ayahCount,
  }) async {
    final completeOffline = await isSurahDownloaded(reciter, surah, ayahCount);
    final directory = await _surahDirectory(reciter, surah);
    if (!completeOffline && await directory.exists()) {
      await directory.delete(recursive: true);
      await directory.create(recursive: true);
    }
    final sources = <AudioSource>[];
    for (var ayah = 1; ayah <= ayahCount; ayah++) {
      final file = File('${directory.path}/${_fileName(surah, ayah)}');
      sources.add(await file.exists()
        ? AudioSource.file(file.path)
        : AudioSource.uri(_audioUri(reciter, surah, ayah)));
    }
    return sources;
  }


  static Future<void> cleanupExpiredDownloads() async {
    final root = await getApplicationSupportDirectory();
    final recitations = Directory('\${root.path}/recitations');
    if (!await recitations.exists()) return;
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    await for (final reciterDirectory in recitations.list(followLinks: false)) {
      if (reciterDirectory is! Directory) continue;
      await for (final surahDirectory in reciterDirectory.list(followLinks: false)) {
        if (surahDirectory is! Directory) continue;
        final surah = int.tryParse(surahDirectory.uri.pathSegments.where((part) => part.isNotEmpty).last);
        if (surah == null) continue;
        final key = 'recitation_downloaded_at_\${reciterDirectory.uri.pathSegments.where((part) => part.isNotEmpty).last}_$surah';
        final downloadedAt = prefs.getInt(key);
        if (downloadedAt == null || now - downloadedAt > const Duration(days: 7).inMilliseconds) {
          await surahDirectory.delete(recursive: true);
          await prefs.remove(key);
        }
      }
    }
  }

  static Future<void> deleteSurah(QuranReciter reciter, int surah) async {
    final directory = await _surahDirectory(reciter, surah);
    if (await directory.exists()) await directory.delete(recursive: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_downloadKey(reciter, surah));
  }
}
