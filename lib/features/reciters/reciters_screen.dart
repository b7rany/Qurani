import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/audio/mp3quran_api.dart';
import '../../core/theme/app_colors.dart';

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
  List<QuranReciter> _reciters = [];
  List<QuranRecitation> _recitations = [];
  QuranReciter? _selectedReciter;
  String? _selectedRecitation;
  int _surah = 1;
  bool _loading = true;
  bool _loadingRecitations = false;
  bool _playing = false;
  bool _hasLoadedAudio = false;
  String? _error;
  String? _nowPlaying;

  @override
  void initState() {
    super.initState();
    _loadReciters();
    _player.playerStateStream.listen((state) {
      if (mounted) setState(() => _playing = state.playing);
    });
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

  Future<void> _chooseReciter(QuranReciter reciter) async {
    setState(() {
      _selectedReciter = reciter;
      _recitations = [];
      _selectedRecitation = null;
      _hasLoadedAudio = false;
      _nowPlaying = null;
      _loadingRecitations = true;
      _error = null;
    });
    await _player.stop();
    try {
      final rows = await Mp3QuranApi.recitations(reciter.code);
      if (!mounted) return;
      setState(() {
        _recitations = rows;
        _selectedRecitation = rows.isEmpty ? null : rows.first.code;
        _loadingRecitations = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loadingRecitations = false; _error = e.toString(); });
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
      final url = await Mp3QuranApi.surahAudioUrl(code, _surah);
      await _player.setUrl(url);
      _hasLoadedAudio = true;
      await _player.play();
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'تعذر تشغيل التلاوة: $e'; });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final filtered = _reciters.where((r) =>
      r.name.contains(_search.text) || r.nameLatin.toLowerCase().contains(_search.text.toLowerCase())
    ).toList();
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
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text('القراء المتاحون: ${_reciters.length}',
                    style: TextStyle(color: q.textMuted, fontWeight: FontWeight.w700)),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final reciter = filtered[index];
                    final selected = _selectedReciter?.code == reciter.code;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: q.tintA,
                        child: Icon(Icons.person_rounded, color: q.accent),
                      ),
                      title: Text(reciter.name, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
                      subtitle: Text('${reciter.nameLatin} • ${reciter.recitationCount} تلاوات',
                        style: TextStyle(color: q.textMuted)),
                      trailing: Icon(selected ? Icons.check_circle : Icons.play_circle_outline, color: q.accent),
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

  Widget _playerPanel(QuraniColors q) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
    decoration: BoxDecoration(color: q.surface, border: Border(top: BorderSide(color: q.border))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(_selectedReciter!.name, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      if (_loadingRecitations)
        const LinearProgressIndicator()
      else if (_recitations.isEmpty)
        Text('لا توجد تلاوات متاحة لهذا القارئ.', style: TextStyle(color: q.textMuted))
      else ...[
        DropdownButtonFormField<String>(
          key: ValueKey(_selectedRecitation),
          initialValue: _selectedRecitation,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'الرواية / نمط التلاوة'),
          items: _recitations.map((r) => DropdownMenuItem(
            value: r.code,
            child: Text('${r.riwayah.isEmpty ? 'رواية غير محددة' : r.riwayah} — ${r.style}'),
          )).toList(),
          onChanged: (v) async {
            await _player.stop();
            if (!mounted) return;
            setState(() {
              _selectedRecitation = v;
              _hasLoadedAudio = false;
              _nowPlaying = null;
            });
          },
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          key: ValueKey(_surah),
          initialValue: _surah,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'السورة'),
          items: _surahNames.asMap().entries.map((e) => DropdownMenuItem(
            value: e.key + 1,
            child: Text('${e.key + 1} - ${e.value}'),
          )).toList(),
          onChanged: (v) => setState(() {
            _surah = v ?? 1;
            _hasLoadedAudio = false;
            _nowPlaying = null;
          }),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: _play,
          icon: Icon(_playing ? Icons.pause_circle : Icons.play_circle),
          label: Text(_playing ? 'إيقاف مؤقت' : (_hasLoadedAudio ? 'متابعة التلاوة' : 'تشغيل التلاوة')),
        ),
        if (_nowPlaying != null)
          Text('التلاوة: $_nowPlaying', textAlign: TextAlign.center,
            style: TextStyle(color: q.textMuted)),
      ],
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
        ),
      const SizedBox(height: 4),
      Text('يحتاج الاتصال بالإنترنت لتشغيل الصوت. مصدر الفهرس والملفات: MP3Quran API.',
        style: TextStyle(color: q.textMuted, fontSize: 11), textAlign: TextAlign.center),
    ]),
  );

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
