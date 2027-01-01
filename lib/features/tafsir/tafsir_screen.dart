import 'package:material_ui/material_ui.dart';
import '../../core/content/offline_content.dart';
import '../../core/theme/app_colors.dart';

const _surahNames = <String>[
'الفاتحة','البقرة','آل عمران','النساء','المائدة','الأنعام','الأعراف','الأنفال','التوبة','يونس','هود','يوسف','الرعد','إبراهيم','الحجر','النحل','الإسراء','الكهف','مريم','طه','الأنبياء','الحج','المؤمنون','النور','الفرقان','الشعراء','النمل','القصص','العنكبوت','الروم','لقمان','السجدة','الأحزاب','سبأ','فاطر','يس','الصافات','ص','الزمر','غافر','فصلت','الشورى','الزخرف','الدخان','الجاثية','الأحقاف','محمد','الفتح','الحجرات','ق','الذاريات','الطور','النجم','القمر','الرحمن','الواقعة','الحديد','المجادلة','الحشر','الممتحنة','الصف','الجمعة','المنافقون','التغابن','الطلاق','التحريم','الملك','القلم','الحاقة','المعارج','نوح','الجن','المزمل','المدثر','القيامة','الإنسان','المرسلات','النبأ','النازعات','عبس','التكوير','الانفطار','المطففين','الانشقاق','البروج','الطارق','الأعلى','الغاشية','الفجر','البلد','الشمس','الليل','الضحى','الشرح','التين','العلق','القدر','البينة','الزلزلة','العاديات','القارعة','التكاثر','العصر','الهمزة','الفيل','قريش','الماعون','الكوثر','الكافرون','النصر','المسد','الإخلاص','الفلق','الناس',
];

class TafsirScreen extends StatefulWidget {
  const TafsirScreen({super.key, this.initialSurah = 1, this.initialAyah = 1});
  final int initialSurah;
  final int initialAyah;
  @override
  State<TafsirScreen> createState() => _TafsirScreenState();
}

class _TafsirScreenState extends State<TafsirScreen> {
  late int _surah;
  late final TextEditingController _ayahController;
  bool _loading = false;
  String? _error;
  String _source = 'الميسر';
  List<String> _sources = const ['الميسر', 'المختصر'];
  bool _missingLibrary = false;
  bool _downloading = false;
  double? _downloadProgress;
  List<String> _blocks = [];

  @override
  void initState() {
    super.initState();
    _surah = widget.initialSurah.clamp(1, 114);
    _ayahController = TextEditingController(text: widget.initialAyah.toString());
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void dispose() { _ayahController.dispose(); super.dispose(); }

  Future<void> _init() async {
    try {
      // Copy the bundled database into the app's private storage on first use.
      if (!await OfflineContent.hasQuranDatabase()) {
        await OfflineContent.downloadQuranLibrary();
      }
      final sources = await OfflineContent.availableTafsirSources();
      if (!mounted) return;
      setState(() {
        _sources = sources;
        _missingLibrary = false;
        if (!sources.contains(_source)) _source = sources.first;
      });
      await _loadTafsir();
    } catch (_) {
      if (mounted) {
        setState(() {
          _missingLibrary = true;
          _error = 'قاعدة التفسير غير منزّلة بعد. نزّلها مرة واحدة لتعمل دون إنترنت.';
        });
      }
    }
  }

  Future<void> _downloadLibrary() async {
    if (_downloading) return;
    setState(() {
      _downloading = true;
      _downloadProgress = null;
      _error = null;
    });
    try {
      await OfflineContent.downloadQuranLibrary(
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() => _downloadProgress =
              total == null || total <= 0 ? null : (received / total).clamp(0.0, 1.0));
        },
      );
      if (!mounted) return;
      setState(() => _downloading = false);
      await _init();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = 'تعذر تنزيل قاعدة التفسير: $error';
      });
    }
  }

  Future<void> _loadTafsir() async {
    final ayah = int.tryParse(_ayahController.text.trim());
    if (ayah == null || ayah < 1) {
      setState(() => _error = 'أدخل رقم آية صحيحاً.');
      return;
    }
    setState(() { _loading = true; _error = null; _blocks = []; });
    try {
      final tafsir = await OfflineContent.tafsir(surah: _surah, ayah: ayah, source: _source);
      final asbab = await OfflineContent.asbabAlNuzul(surah: _surah, ayah: ayah);
      if (!mounted) return;
      setState(() {
        if (tafsir != null && tafsir.trim().isNotEmpty) {
          final reference = _source == 'الميسر'
              ? 'مجمع الملك فهد لطباعة المصحف الشريف'
              : 'مركز تفسير للدراسات القرآنية';
          _blocks.add('التفسير: $_source\nالمصدر: $reference\n\n$tafsir');
        }
        _blocks.add(
          'أسباب النزول\n'
          'المصدر: قاعدة بيانات تفسير (ayah_content_nozool) — روايات منتقاة؛ يُرجع في التخريج الكامل لكتب الأسباب المعتمدة\n\n'
          '${asbab ?? 'لا يوجد سبب نزول موثق لهذه الآية في قاعدة البيانات المحلية.'}',
        );
        if (tafsir == null) _error = 'تعذر العثور على نص التفسير. تأكد من تنزيل المكتبة.';
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _missingLibrary = true;
          _error = 'قاعدة التفسير غير منزّلة بعد. نزّلها مرة واحدة لتعمل دون إنترنت.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Scaffold(
      backgroundColor: q.background,
      appBar: AppBar(title: const Text('التفاسير وأسباب النزول'), centerTitle: true),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF155B43), Color(0xFF0A382C)]), borderRadius: BorderRadius.circular(22)),
          child: const Row(children: [
            Icon(Icons.auto_stories_rounded, color: Color(0xFFE7CF97), size: 34), SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('تدبّر معاني الآيات', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
              SizedBox(height: 5),
              Text('اختر السورة ورقم الآية لعرض التفسير من مصدره.', style: TextStyle(color: Color(0xFFE8D9B8), fontSize: 12)),
            ])),
          ]),
        ),
        const SizedBox(height: 20),
        Text('السورة', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
        const SizedBox(height: 7),
        DropdownButtonFormField<int>(
          initialValue: _surah, isExpanded: true,
          decoration: InputDecoration(filled: true, fillColor: q.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: q.border))),
          items: [for (var i = 0; i < _surahNames.length; i++)
            DropdownMenuItem(value: i + 1, child: Text('${i + 1}. ${_surahNames[i]}'))],
          onChanged: (value) => setState(() { _surah = value ?? 1; _blocks = []; _error = null; }),
        ),
        const SizedBox(height: 14),
        Text('رقم الآية', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
        const SizedBox(height: 7),
        TextField(controller: _ayahController, keyboardType: TextInputType.number, textDirection: TextDirection.rtl,
          decoration: InputDecoration(hintText: 'مثال: 1', filled: true, fillColor: q.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: q.border)))),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey(_sources.join('|')),
          initialValue: _source,
          decoration: InputDecoration(labelText: 'اختر التفسير', filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
          items: [
            for (final name in _sources)
              DropdownMenuItem(
                value: name,
                child: Text(name == 'الميسر' ? 'التفسير الميسر' : name == 'المختصر' ? 'المختصر في التفسير' : 'تفسير $name'),
              ),
          ],
          onChanged: (value) => setState(() { _source = value ?? 'الميسر'; _blocks = []; }),
        ),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: _loading || _downloading ? null : _init,
          icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search_rounded),
          label: Text(_loading ? 'جارٍ التحميل...' : 'عرض التفسير'),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        )),
        if (_error != null) ...[
          const SizedBox(height: 18),
          Text(_error!, style: TextStyle(color: q.textMuted), textAlign: TextAlign.center),
        ],
        if (_missingLibrary) ...[
          const SizedBox(height: 12),
          if (_downloading) ...[
            LinearProgressIndicator(value: _downloadProgress),
            const SizedBox(height: 6),
            Text('جارٍ تجهيز قاعدة التفسير...',
                textAlign: TextAlign.center, style: TextStyle(color: q.textMuted)),
          ] else
            OutlinedButton.icon(
              onPressed: _downloadLibrary,
              icon: const Icon(Icons.cloud_download_outlined),
              label: const Text('تنزيل قاعدة التفسير للعمل دون إنترنت'),
            ),
        ],
        for (final block in _blocks) ...[
          const SizedBox(height: 18),
          Container(padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: q.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: q.border)),
            child: SelectableText(block, textDirection: TextDirection.rtl,
              style: TextStyle(color: q.textStrong, fontSize: 16, height: 1.8))),
        ],
        const SizedBox(height: 20),
        Text('المصادر: مركز تفسير للدراسات القرآنية ومجمع الملك فهد. أسباب النزول تظهر للآيات التي لها توثيق في قاعدة البيانات.',
          textAlign: TextAlign.center, style: TextStyle(color: q.textMuted, fontSize: 10, height: 1.5)),
      ]),
    );
  }
}
