import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

const _surahNames = <String>[
'الفاتحة','البقرة','آل عمران','النساء','المائدة','الأنعام','الأعراف','الأنفال','التوبة','يونس','هود','يوسف','الرعد','إبراهيم','الحجر','النحل','الإسراء','الكهف','مريم','طه','الأنبياء','الحج','المؤمنون','النور','الفرقان','الشعراء','النمل','القصص','العنكبوت','الروم','لقمان','السجدة','الأحزاب','سبأ','فاطر','يس','الصافات','ص','الزمر','غافر','فصلت','الشورى','الزخرف','الدخان','الجاثية','الأحقاف','محمد','الفتح','الحجرات','ق','الذاريات','الطور','النجم','القمر','الرحمن','الواقعة','الحديد','المجادلة','الحشر','الممتحنة','الصف','الجمعة','المنافقون','التغابن','الطلاق','التحريم','الملك','القلم','الحاقة','المعارج','نوح','الجن','المزمل','المدثر','القيامة','الإنسان','المرسلات','النبأ','النازعات','عبس','التكوير','الانفطار','المطففين','الانشقاق','البروج','الطارق','الأعلى','الغاشية','الفجر','البلد','الشمس','الليل','الضحى','الشرح','التين','العلق','القدر','البينة','الزلزلة','العاديات','القارعة','التكاثر','العصر','الهمزة','الفيل','قريش','الماعون','الكوثر','الكافرون','النصر','المسد','الإخلاص','الفلق','الناس',
];

class TafsirScreen extends StatefulWidget {
  const TafsirScreen({super.key});
  @override
  State<TafsirScreen> createState() => _TafsirScreenState();
}

class _TafsirScreenState extends State<TafsirScreen> {
  int _surah = 1;
  final _ayahController = TextEditingController(text: '1');
  bool _loading = false;
  String? _error;
  List<String> _blocks = [];

  @override
  void dispose() { _ayahController.dispose(); super.dispose(); }

  Future<void> _loadTafsir() async {
    final ayah = int.tryParse(_ayahController.text.trim());
    if (ayah == null || ayah < 1) {
      setState(() => _error = 'أدخل رقم آية صحيحاً.');
      return;
    }
    setState(() { _loading = true; _error = null; _blocks = []; });
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
      final uri = Uri.https('quranenc.com', '/api/v1/tafsir/aya/arabic_moyassar/$_surah/$ayah');
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) throw const HttpException('Tafsir unavailable');
      final decoded = jsonDecode(body);
      final raw = decoded is Map<String, dynamic> ? decoded['result'] : decoded;
      final items = raw is List ? raw : (raw is Map ? [raw] : const []);
      final texts = items.whereType<Map>()
        .map((item) => (item['text'] ?? '').toString().trim())
        .where((value) => value.isNotEmpty).toList();
      if (!mounted) return;
      setState(() { _blocks = texts; if (texts.isEmpty) _error = 'لا يتوفر تفسير لهذه الآية في المصدر.'; });
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر تحميل التفسير. تحقق من الاتصال ثم أعد المحاولة.');
    } finally {
      client?.close(force: true);
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Scaffold(
      backgroundColor: q.background,
      appBar: AppBar(title: const Text('التفسير الميسر'), centerTitle: true),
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
          value: _surah, isExpanded: true,
          decoration: InputDecoration(filled: true, fillColor: q.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: q.border))),
          items: [for (var i = 0; i < _surahNames.length; i++)
            DropdownMenuItem(value: i + 1, child: Text((i + 1).toString() + '. ' + _surahNames[i]))],
          onChanged: (value) => setState(() { _surah = value ?? 1; _blocks = []; _error = null; }),
        ),
        const SizedBox(height: 14),
        Text('رقم الآية', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
        const SizedBox(height: 7),
        TextField(controller: _ayahController, keyboardType: TextInputType.number, textDirection: TextDirection.rtl,
          decoration: InputDecoration(hintText: 'مثال: 1', filled: true, fillColor: q.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: q.border)))),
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
        Text('المصدر: موسوعة القرآن الكريم QuranEnc.com — التفسير الميسر. يُعرض النص كما يورده المصدر.',
          textAlign: TextAlign.center, style: TextStyle(color: q.textMuted, fontSize: 10, height: 1.5)),
      ]),
    );
  }
}
