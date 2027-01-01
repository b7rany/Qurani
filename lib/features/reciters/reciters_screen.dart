import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/audio/mp3quran_api.dart';
import '../../core/audio/offline_audio_store.dart';
import '../../core/theme/app_colors.dart';

enum _RepeatMode { none, repeatSurah, nextSurah }

const _surahNames = <String>[
  'الفاتحة','البقرة','آل عمران','النساء','المائدة','الأنعام','الأعراف','الأنفال','التوبة','يونس',
  'هود','يوسف','الرعد','إبراهيم','الحجر','النحل','الإسراء','الكهف','مريم','طه',
  'الأنبياء','الحج','المؤمنون','النور','الفرقان','الشعراء','النمل','القصص','العنكبوت','الروم',
  'لقمان','السجدة','الأحزاب','سبأ','فاطر','يس','الصافات','ص','الزمر','غافر',
  'فصلت','الشورى','الزخرف','الدخان','الجاثية','الأحقاف','محمد','الفتح','الحجرات','ق',
  'الذاريات','الطور','النجم','القمر','الرحمن','الواقعة','الحديد','المجادلة','الحشر','الممتحنة',
  'الصف','الجمعة','المنافقون','التغابن','الطلاق','التحريم','الملك','القلم','الحاقة','المعارج',
  'نوح','الجن','المزمل','المدثر','القيامة','الإنسان','المرسلات','النبأ','النازعات','عبس',
  'التكوير','الانفطار','المطففين','الانشقاق','البروج','الطارق','الأعلى','الغاشية','الفجر','البلد',
  'الشمس','الليل','الضحى','الشرح','التين','العلق','القدر','البينة','الزلزلة','العاديات',
  'القارعة','التكاثر','العصر','الهمزة','الفيل','قريش','الماعون','الكوثر','الكافرون','النصر',
  'المسد','الإخلاص','الفلق','الناس'
];

class RecitersScreen extends StatefulWidget {
  const RecitersScreen({super.key});
  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  final _player = AudioPlayer();
  final _search = TextEditingController();
  final List<StreamSubscription<dynamic>> _subs = [];
  List<QuranReciter> _reciters = [];
  List<QuranRecitation> _recitations = [];
  Set<String> _favoriteReciters = {};
  bool _favoritesOnly = false;
  QuranReciter? _selectedReciter;
  String? _selectedRecitation;
  int _surah = 1;
  bool _loading = true;
  bool _loadingRecitations = false;
  bool _playing = false;
  bool _hasLoadedAudio = false;
  bool _downloadingAudio = false;
  bool _offlineAvailable = false;
  double? _audioProgress;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  _RepeatMode _repeatMode = _RepeatMode.none;
  String? _error;
  String? _nowPlaying;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadReciters();
    _subs.add(_player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() => _playing = state.playing);
      if (state.processingState == ProcessingState.completed) {
        _onTrackCompleted();
      }
    }));
    _subs.add(_player.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    }));
    _subs.add(_player.durationStream.listen((dur) {
      if (mounted && dur != null) setState(() => _duration = dur);
    }));
  }

  Future<void> _onTrackCompleted() async {
    if (_repeatMode == _RepeatMode.repeatSurah) {
      await _player.seek(Duration.zero);
      await _player.play();
    } else if (_repeatMode == _RepeatMode.nextSurah && _surah < 114) {
      await _selectSurah(_surah + 1, autoPlay: true);
    } else {
      await _player.pause();
      await _player.seek(Duration.zero);
    }
  }

  Future<void> _selectSurah(int nextSurah, {bool autoPlay = false}) async {
    final target = nextSurah.clamp(1, 114);
    setState(() {
      _surah = target;
      _hasLoadedAudio = false;
      _offlineAvailable = false;
      _nowPlaying = null;
      _position = Duration.zero;
      _duration = Duration.zero;
    });
    await _player.stop();
    await _refreshOfflineState();
    if (autoPlay && mounted) {
      await _play();
    }
  }

  Future<void> _loadReciters() async {
    setState(() { _loading = true; _error = null; });
    try {
      final rows = await Mp3QuranApi.reciters();
      if (!mounted) return;
      setState(() { _reciters = rows; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = e.toString(); });
    }
  }

  Future<void> _refreshOfflineState() async {
    final code = _selectedRecitation;
    if (code == null) return;
    final ready = await OfflineAudioStore.isDownloaded(recitationCode: code, surah: _surah);
    if (mounted) setState(() => _offlineAvailable = ready);
  }

  Future<void> _chooseReciter(QuranReciter reciter) async {
    setState(() {
      _selectedReciter = reciter;
      _recitations = [];
      _selectedRecitation = null;
      _hasLoadedAudio = false;
      _offlineAvailable = false;
      _nowPlaying = null;
      _loadingRecitations = true;
      _error = null;
    });
    await _player.stop();
    try {
      final rows = await Mp3QuranApi.recitations(reciter.code);
      if (!mounted) return;
      setState(() {
        _recitations = rows.where((r) => r.riwayah.contains('حفص')).toList();
        _selectedRecitation = _recitations.isEmpty ? null : _recitations.first.code;
        _loadingRecitations = false;
      });
      await _refreshOfflineState();
    } catch (e) {
      if (!mounted) return;
      setState(() { _loadingRecitations = false; _error = e.toString(); });
    }
  }

  Future<void> _deleteAudio() async {
    final code = _selectedRecitation;
    if (code == null) return;
    await _player.stop();
    await OfflineAudioStore.delete(recitationCode: code, surah: _surah);
    if (mounted) setState(() { _offlineAvailable = false; _hasLoadedAudio = false; _playing = false; });
  }

  Future<void> _downloadAudio() async {
    final code = _selectedRecitation;
    if (code == null || _downloadingAudio) return;
    setState(() { _downloadingAudio = true; _audioProgress = null; _error = null; });
    try {
      final url = await Mp3QuranApi.surahAudioUrl(code, _surah);
      await OfflineAudioStore.download(
        recitationCode: code,
        surah: _surah,
        url: url,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() => _audioProgress = total == null || total <= 0
              ? null : (received / total).clamp(0.0, 1.0));
        },
      );
      if (mounted) setState(() { _offlineAvailable = true; _hasLoadedAudio = false; });
    } catch (e) {
      if (mounted) setState(() => _error = 'تعذر تنزيل التلاوة: $e');
    } finally {
      if (mounted) setState(() { _downloadingAudio = false; _audioProgress = null; });
    }
  }

  Future<void> _play() async {
    final code = _selectedRecitation;
    if (code == null) return;
    if (_playing) {
      await _player.pause();
      return;
    }
    if (_hasLoadedAudio) {
      await _player.play();
      return;
    }
    setState(() { _error = null; _nowPlaying = _surahNames[_surah - 1]; });
    try {
      final local = await OfflineAudioStore.fileFor(recitationCode: code, surah: _surah);
      if (await local.exists() && await local.length() > 1024) {
        await _player.setFilePath(local.path);
      } else {
        final url = await Mp3QuranApi.surahAudioUrl(code, _surah);
        await _player.setUrl(url);
      }
      _hasLoadedAudio = true;
      await _player.play();
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'تعذر تشغيل التلاوة: $e'; });
    }
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _search.dispose();
    _player.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final totalSeconds = d.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _cycleRepeatMode() {
    setState(() {
      _repeatMode = switch (_repeatMode) {
        _RepeatMode.none => _RepeatMode.repeatSurah,
        _RepeatMode.repeatSurah => _RepeatMode.nextSurah,
        _RepeatMode.nextSurah => _RepeatMode.none,
      };
    });
  }

  String get _repeatLabel => switch (_repeatMode) {
        _RepeatMode.none => 'التكرار: متوقف',
        _RepeatMode.repeatSurah => 'تكرار السورة',
        _RepeatMode.nextSurah => 'الانتقال للسورة التالية',
      };

  IconData get _repeatIcon => switch (_repeatMode) {
        _RepeatMode.none => Icons.repeat_rounded,
        _RepeatMode.repeatSurah => Icons.repeat_one_rounded,
        _RepeatMode.nextSurah => Icons.queue_music_rounded,
      };

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('audio.favoriteReciters') ?? const [];
    if (mounted) setState(() => _favoriteReciters = saved.toSet());
  }

  Future<void> _toggleFavorite(String code) async {
    final next = Set<String>.from(_favoriteReciters);
    if (!next.remove(code)) next.add(code);
    setState(() => _favoriteReciters = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('audio.favoriteReciters', next.toList());
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final filtered = _reciters.where((r) {
      if (_favoritesOnly && !_favoriteReciters.contains(r.code)) return false;
      final query = _search.text;
      if (query.isEmpty) return true;
      return r.name.contains(query) ||
          r.nameLatin.toLowerCase().contains(query.toLowerCase());
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('القراء والتلاوات'), centerTitle: true),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null && _reciters.isEmpty
          ? _errorView(q)
          : Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'ابحث باسم القارئ...',
                  ),
                  style: TextStyle(color: q.textStrong),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'القراء المتاحون: ${filtered.length}',
                        style: TextStyle(color: q.textMuted, fontWeight: FontWeight.w700),
                      ),
                    ),
                    FilterChip(
                      label: Text('المفضلة (${_favoriteReciters.length})'),
                      selected: _favoritesOnly,
                      onSelected: (value) => setState(() => _favoritesOnly = value),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final reciter = filtered[index];
                    final selected = _selectedReciter?.code == reciter.code;
                    final isFav = _favoriteReciters.contains(reciter.code);
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: q.tintA,
                        child: Icon(Icons.person_rounded, color: q.accent),
                      ),
                      title: Text(reciter.name, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
                      subtitle: Text('${reciter.nameLatin} • ${reciter.recitationCount} تلاوات',
                        style: TextStyle(color: q.textMuted)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: isFav ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                            icon: Icon(
                              isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                              color: isFav ? q.gold : q.textMuted,
                            ),
                            onPressed: () => _toggleFavorite(reciter.code),
                          ),
                          Icon(selected ? Icons.check_circle : Icons.play_circle_outline, color: q.accent),
                        ],
                      ),
                      selected: selected,
                      onTap: () => _chooseReciter(reciter),
                    );
                  },
                ),
              ),
              if (_selectedReciter != null) _playerPanel(q),
            ]),
    );
  }

  Widget _playerPanel(QuraniColors q) {
    final maxMs = _duration.inMilliseconds > 0 ? _duration.inMilliseconds.toDouble() : 1.0;
    final posMs = _position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();
    return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
    decoration: BoxDecoration(color: q.surface, border: Border(top: BorderSide(color: q.border))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(
        children: [
          Expanded(
            child: Text(_selectedReciter!.name, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w900)),
          ),
          TextButton.icon(
            onPressed: _cycleRepeatMode,
            icon: Icon(_repeatIcon, size: 18),
            label: Text(_repeatLabel, style: const TextStyle(fontSize: 11)),
          ),
        ],
      ),
      const SizedBox(height: 6),
      if (_loadingRecitations)
        const LinearProgressIndicator()
      else if (_recitations.isEmpty)
        Text('لا توجد تلاوات متاحة لهذا القارئ.', style: TextStyle(color: q.textMuted))
      else ...[
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.verified_rounded, color: q.accent),
          title: Text('حفص عن عاصم', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
          subtitle: Text(_recitations.first.riwayah, style: TextStyle(color: q.textMuted)),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<int>(
          key: ValueKey(_surah),
          initialValue: _surah,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'السورة'),
          items: _surahNames.asMap().entries.map((e) => DropdownMenuItem(
            value: e.key + 1,
            child: Text('${e.key + 1} - ${e.value}'),
          )).toList(),
          onChanged: (v) => _selectSurah(v ?? 1),
        ),
        if (_hasLoadedAudio && _duration > Duration.zero) ...[
          const SizedBox(height: 8),
          Slider(
            value: posMs,
            max: maxMs,
            onChanged: (value) => _player.seek(Duration(milliseconds: value.round())),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(_position), style: TextStyle(color: q.textMuted, fontSize: 11)),
                Text(_formatDuration(_duration), style: TextStyle(color: q.textMuted, fontSize: 11)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _downloadingAudio ? null : (_offlineAvailable ? _deleteAudio : _downloadAudio),
          icon: Icon(_offlineAvailable ? Icons.delete_outline_rounded : Icons.download_for_offline_rounded),
          label: Text(_offlineAvailable ? 'حذف التنزيل' : 'تنزيل السورة للاستماع دون إنترنت'),
        ),
        if (_downloadingAudio) ...[
          const SizedBox(height: 7),
          LinearProgressIndicator(value: _audioProgress),
          const SizedBox(height: 4),
          Text('جارٍ تنزيل التلاوة...', textAlign: TextAlign.center, style: TextStyle(color: q.textMuted, fontSize: 11)),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              tooltip: 'السورة السابقة',
              onPressed: _surah > 1 ? () => _selectSurah(_surah - 1, autoPlay: _playing) : null,
              icon: const Icon(Icons.skip_next_rounded),
            ),
            Expanded(
              child: FilledButton.icon(
                onPressed: _play,
                icon: Icon(_playing ? Icons.pause_circle : Icons.play_circle),
                label: Text(_playing ? 'إيقاف مؤقت' : (_hasLoadedAudio ? 'متابعة التلاوة' : 'تشغيل التلاوة')),
              ),
            ),
            IconButton(
              tooltip: 'السورة التالية',
              onPressed: _surah < 114 ? () => _selectSurah(_surah + 1, autoPlay: _playing) : null,
              icon: const Icon(Icons.skip_previous_rounded),
            ),
          ],
        ),
        if (_nowPlaying != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('التلاوة: $_nowPlaying', textAlign: TextAlign.center,
              style: TextStyle(color: q.textMuted)),
          ),
      ],
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
        ),
      const SizedBox(height: 4),
      Text('يمكن تشغيل السورة عبر الإنترنت أو تنزيلها وحفظها على الهاتف للاستماع دون اتصال. مصدر الفهرس والملفات: MP3Quran API.',
        style: TextStyle(color: q.textMuted, fontSize: 11), textAlign: TextAlign.center),
    ]),
  );
  }

  Widget _errorView(QuraniColors q) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.cloud_off, size: 48, color: q.accent),
        const SizedBox(height: 12),
        Text(_error ?? 'تعذر تحميل القراء', style: TextStyle(color: q.textStrong), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _loadReciters, icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة')),
      ]),
    ),
  );
}
