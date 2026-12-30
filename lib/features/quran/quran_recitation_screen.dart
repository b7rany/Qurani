import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import 'quran_data.dart';
import 'quran_recitation_service.dart';

class QuranRecitationScreen extends StatefulWidget {
  const QuranRecitationScreen({super.key});

  @override
  State<QuranRecitationScreen> createState() => _QuranRecitationScreenState();
}

class _QuranRecitationScreenState extends State<QuranRecitationScreen> {
  final AudioPlayer _player = AudioPlayer();
  late final Future<List<QuranReciter>> _recitersFuture = _loadReciters();
  int _reciterId = 15;
  int _surah = 1;
  bool _busy = false;
  double _progress = 0;
  String? _error;
  bool _downloaded = false;

  Future<List<QuranReciter>> _loadReciters() async {
    final json = await rootBundle.loadString('assets/quran/reciters.json');
    final decoded = jsonDecode(json) as List<dynamic>;
    return decoded.map((item) => QuranReciter.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  void initState() {
    super.initState();
    _refreshDownloadState();
  }

  Future<void> _refreshDownloadState() async {
    try {
      final reciters = await _recitersFuture;
      final reciter = reciters.firstWhere((item) => item.id == _reciterId, orElse: () => reciters.first);
      final quran = await QuranData.load();
      final count = quran.surahs[_surah - 1].ayahCount;
      final downloaded = await QuranRecitationService.isSurahDownloaded(reciter, _surah, count);
      if (mounted) setState(() => _downloaded = downloaded);
    } catch (_) {
      // Keep the screen usable if local storage is temporarily unavailable.
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(QuranReciter reciter, int ayahCount) async {
    setState(() { _busy = true; _error = null; });
    try {
      final sources = await QuranRecitationService.audioSources(
        reciter: reciter, surah: _surah, ayahCount: ayahCount,
      );
      await _player.setAudioSource(ConcatenatingAudioSource(children: sources));
      await _player.play();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download(QuranReciter reciter, int ayahCount) async {
    setState(() { _busy = true; _error = null; _progress = 0; });
    try {
      await QuranRecitationService.downloadSurah(
        reciter: reciter, surah: _surah, ayahCount: ayahCount,
        onProgress: (completed, total) {
          if (!mounted) return;
          setState(() => _progress = completed / total);
        },
      );
      if (mounted) setState(() => _downloaded = true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(QuranReciter reciter) async {
    await _player.stop();
    await QuranRecitationService.deleteSurah(reciter, _surah);
    if (mounted) setState(() => _downloaded = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التلاوات والتنزيلات')),
      body: FutureBuilder<List<QuranReciter>>(
        future: _recitersFuture,
        builder: (context, reciterSnapshot) {
          if (!reciterSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final reciters = reciterSnapshot.data!;
          final reciter = reciters.firstWhere((item) => item.id == _reciterId, orElse: () => reciters.first);
          return FutureBuilder<QuranData>(
            future: QuranData.load(),
            initialData: QuranData.cachedData,
            builder: (context, quranSnapshot) {
              if (!quranSnapshot.hasData) return const Center(child: CircularProgressIndicator());
              final surahs = quranSnapshot.data!.surahs;
              final selected = surahs[_surah - 1];
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<int>(
                    value: _reciterId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'القارئ', border: OutlineInputBorder()),
                    items: [for (final item in reciters) DropdownMenuItem(
                      value: item.id,
                      child: Text('${item.name} — ${item.bitrate}'),
                    )],
                    onChanged: _busy ? null : (value) {
                      if (value == null) return;
                      setState(() { _reciterId = value; _downloaded = false; });
                      _refreshDownloadState();
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _surah,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'السورة', border: OutlineInputBorder()),
                    items: [for (final item in surahs) DropdownMenuItem(value: item.number, child: Text(item.name))],
                    onChanged: _busy ? null : (value) {
                      if (value == null) return;
                      setState(() { _surah = value; _downloaded = false; });
                      _refreshDownloadState();
                    },
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('رواية حفص عن عاصم • ${selected.ayahCount} آية', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _busy ? null : () => _play(reciter, selected.ayahCount),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('استماع متصل للسورة'),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : () => _download(reciter, selected.ayahCount),
                            icon: const Icon(Icons.download_for_offline_outlined),
                            label: Text(_downloaded ? 'إعادة التحقق من تنزيل السورة' : 'تنزيل السورة للاستماع دون إنترنت'),
                          ),
                          if (_downloaded)
                            TextButton.icon(
                              onPressed: _busy ? null : () => _delete(reciter),
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('حذف تنزيل هذه السورة'),
                            ),
                          if (_busy) ...[
                            const SizedBox(height: 8),
                            LinearProgressIndicator(value: _progress == 0 ? null : _progress),
                            const SizedBox(height: 4),
                            Text('التنزيل: ${(_progress * 100).round()}%', textAlign: TextAlign.center),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: StreamBuilder<PlayerState>(
                        stream: _player.playerStateStream,
                        builder: (context, snapshot) {
                          final playing = snapshot.data?.playing ?? false;
                          final completed = snapshot.data?.processingState == ProcessingState.completed;
                          return Row(
                            children: [
                              IconButton(
                                tooltip: playing ? 'إيقاف مؤقت' : 'تشغيل',
                                onPressed: _player.audioSource == null
                                  ? null
                                  : () => completed ? _player.seek(Duration.zero).then((_) => _player.play()) : playing ? _player.pause() : _player.play(),
                                icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, size: 42),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(child: Text('مشغل التلاوة')),
                              IconButton(
                                tooltip: 'الآية التالية',
                                onPressed: () => _player.seekToNext(),
                                icon: const Icon(Icons.skip_next_rounded),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  if (_error != null)
                    Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  const SizedBox(height: 8),
                  const Text(
                    'Quran data provided by Quran Foundation. التسجيلات من EveryAyah.com؛ وتُنسب إلى القارئ. التنزيل يبدأ بطلب منك، وتحفظ الملفات داخل مساحة التطبيق الخاصة ولا تُصدّر.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
