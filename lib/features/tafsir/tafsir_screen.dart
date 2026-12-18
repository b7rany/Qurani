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
  List<String> _blocks = [];

  @override
  void initState() {
    super.initState();
    _surah = widget.initialSurah.clamp(1, 114);
    _ayahController = TextEditingController(text: widget.initialAyah.toString());
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTafsir());
  }

  @override
  void dispose() { _ayahController.dispose(); super.dispose(); }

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
        if (tafsir != null && tafsir.trim().isNotEmpty) _blocks.add('التفسير: $_source\n\n$tafsir');
        _blocks.add('أسباب النزول\n\n${asbab ?? 'لا يوجد سبب نزول موثق لهذه الآية في قاعدة البيانات.'}');
        if (tafsir == null) _error = 'تعذر العثور على نص التفسير. تأكد من تنزيل المكتبة.';
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'مكتبة المحتوى غير متاحة. نزّل قاعدة القرآن من المكتبة دون إنترنت.');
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
          initialValue: _source,
          decoration: InputDecoration(labelText: 'اختر التفسير', filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
          items: const [
            DropdownMenuItem(value: 'الميسر', child: Text('التفسير الميسر')),
            DropdownMenuItem(value: 'المختصر', child: Text('المختصر في التفسير')),
            DropdownMenuItem(value: 'السعدي', child: Text('تيسير الكريم الرحمن')),
            DropdownMenuItem(value: 'ابن كثير', child: Text('تفسير ابن كثير')),
            DropdownMenuItem(value: 'الطبري', child: Text('جامع البيان للطبري')),
            DropdownMenuItem(value: 'البغوي', child: Text('معالم التنزيل للبغوي')),
          ],
          onChanged: (value) => setState(() { _source = value ?? 'الميسر'; _blocks = []; }),
        ),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: _loading ? null : _loadTafsir,
          icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search_rounded),
          label: Text(_loading ? 'جارٍ التحميل...' : 'عرض التفسير'),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        )),
        if (_error != null) ...[
          const SizedBox(height: 18),
          Text(_error!, style: TextStyle(color: q.textMuted), textAlign: TextAlign.center),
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
