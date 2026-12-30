import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'quran_data.dart';
import 'quran_study_database.dart';
import 'quranpedia_study_service.dart';

class QuranStudyScreen extends StatefulWidget {
  const QuranStudyScreen({super.key, this.initialSurah = 1, this.initialAyah = 1});

  final int initialSurah;
  final int initialAyah;
  @override
  State<QuranStudyScreen> createState() => _QuranStudyScreenState();
}

class _QuranStudyScreenState extends State<QuranStudyScreen> {
  late int _surah = widget.initialSurah;
  late int _ayah = widget.initialAyah;
  bool _checking = true, _installed = false, _busy = false;
  double _progress = 0;
  String? _error;
  Map<String, dynamic>? _study;
  Map<String, dynamic>? _quranpedia;
  bool _supplementBusy = false;

  @override
  void initState() {
    super.initState();
    _checkDatabase();
  }

  Future<void> _checkDatabase() async {
    final installed = await QuranStudyDatabase.isInstalled();
    if (!mounted) return;
    setState(() { _installed = installed; _checking = false; });
  }

  Future<void> _downloadDatabase() async {
    setState(() { _busy = true; _error = null; _progress = 0; });
    try {
      await QuranStudyDatabase.download(onProgress: (received, total) {
        if (!mounted) return;
        setState(() { _progress = total > 0 ? (received / total).clamp(0.0, 1.0).toDouble() : 0; });
      });
      if (!mounted) return;
      setState(() { _installed = true; _busy = false; });
      await _loadStudy();
    } catch (error) {
      if (!mounted) return;
      setState(() { _busy = false; _error = error.toString(); });
    }
  }

  Future<void> _loadStudy() async {
    setState(() { _busy = true; _error = null; });
    try {
      final pageIndex = await QuranPageIndex.load();
      final page = pageIndex.pageForAyah(_surah, _ayah);
      final result = await QuranStudyDatabase.readAyah(surah: _surah, ayah: _ayah, page: page);
      if (!mounted) return;
      setState(() { _study = result; _busy = false; _quranpedia = null; });
      _loadSupplementaryStudy();
    } catch (error) {
      if (!mounted) return;
      setState(() { _busy = false; _error = error.toString(); });
    }
  }

  Future<void> _loadSupplementaryStudy() async {
    setState(() => _supplementBusy = true);
    try {
      final result = await QuranpediaStudyService.loadAyah(surah: _surah, ayah: _ayah);
      if (!mounted) return;
      setState(() { _quranpedia = result; _supplementBusy = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _supplementBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الدراسة القرآنية')),
      body: FutureBuilder<QuranData>(
        future: QuranData.load(),
        initialData: QuranData.cachedData,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final surahs = snapshot.data!.surahs;
          final selected = surahs[_surah - 1];
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(children: [
                Row(children: [
                  Expanded(flex: 3, child: DropdownButtonFormField<int>(
                    value: _surah, isExpanded: true,
                    decoration: const InputDecoration(labelText: 'السورة', border: OutlineInputBorder()),
                    items: [for (final item in surahs) DropdownMenuItem(value: item.number, child: Text(item.name, overflow: TextOverflow.ellipsis))],
                    onChanged: _busy ? null : (value) {
                      if (value == null) return;
                      setState(() { _surah = value; _ayah = math.min(_ayah, surahs[value - 1].ayahCount).toInt(); _study = null; _quranpedia = null; _supplementBusy = false; });
                    },
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: DropdownButtonFormField<int>(
                    value: _ayah, isExpanded: true,
                    decoration: const InputDecoration(labelText: 'الآية', border: OutlineInputBorder()),
                    items: [for (var number = 1; number <= selected.ayahCount; number++) DropdownMenuItem(value: number, child: Text('$number'))],
                    onChanged: _busy ? null : (value) {
                      if (value == null) return;
                      setState(() { _ayah = value; _study = null; _quranpedia = null; _supplementBusy = false; });
                    },
                  )),
                ]),
                const SizedBox(height: 10),
                if (_checking) const LinearProgressIndicator()
                else if (!_installed)
                  SizedBox(width: double.infinity, child: FilledButton.icon(
                    onPressed: _busy ? null : _downloadDatabase,
                    icon: const Icon(Icons.download_for_offline),
                    label: const Text('تنزيل مكتبة التفسير والعلوم (214 ميغابايت)'),
                  ))
                else
                  SizedBox(width: double.infinity, child: FilledButton.icon(
                    onPressed: _busy ? null : _loadStudy,
                    icon: const Icon(Icons.menu_book_rounded),
                    label: const Text('عرض دراسة الآية دون اتصال'),
                  )),
                OutlinedButton.icon(
                  onPressed: _supplementBusy ? null : _loadSupplementaryStudy,
                  icon: const Icon(Icons.cloud_download_outlined),
                  label: const Text('جلب الموضوعات والوقفات والقراءات والبلاغة'),
                ),
                if (_busy && !_checking) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: _installed ? null : (_progress == 0 ? null : _progress)),
                  const SizedBox(height: 4),
                  Text(_installed ? 'جارٍ تحميل بيانات الآية...' : 'جارٍ تنزيل المكتبة: ${(_progress * 100).round()}%', style: Theme.of(context).textTheme.bodySmall),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  if (!_installed) TextButton(onPressed: _busy ? null : _downloadDatabase, child: const Text('إعادة المحاولة')),
                ],
              ]),
            ),
            const Divider(height: 1),
            Expanded(child: _study == null
              ? ListView(padding: const EdgeInsets.all(12), children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_installed ? 'اختر السورة والآية ثم اضغط «عرض دراسة الآية دون اتصال».' : 'يمكنك جلب معلومات الآية الآن، أو تنزيل المكتبة المحلية الكبيرة لاستخدام التفاسير والتحليل دون اتصال.', textAlign: TextAlign.center),
                  ),
                  ..._buildQuranpediaSections(),
                ])
              : ListView(padding: const EdgeInsets.all(12), children: _buildStudySections())),
          ]);
        },
      ),
    );
  }

  List<Widget> _buildStudySections() {
    final data = _study!;
    final widgets = <Widget>[];
    final tafsirs = data['tafsirs'] as List<dynamic>? ?? const [];
    const tafsirSources = <String, String>{
      'تفسير الطبري': 'أبو جعفر الطبري (ت 310هـ) — جامع البيان',
      'تفسير ابن كثير': 'إسماعيل بن كثير (ت 774هـ) — تفسير القرآن العظيم',
      'تفسير البغوي': 'الحسين بن مسعود البغوي (ت 510هـ) — معالم التنزيل',
      'تفسير السعدي': 'عبد الرحمن السعدي (ت 1376هـ) — تيسير الكريم الرحمن',
      'التفسير الميسر': 'مجمع الملك فهد لطباعة المصحف الشريف',
      'المختصر في التفسير': 'مركز تفسير للدراسات القرآنية',
    };
    widgets.add(_section('التفاسير', tafsirs.isEmpty
      ? const Text('لا يتوفر نص تفسير لهذه الآية في المصادر المحمّلة.')
      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final item in tafsirs) _textEntry(
            "${item['title'] ?? 'تفسير'} — ${tafsirSources[item['title']] ?? 'المصدر مثبت في بيانات القاعدة'}",
            item['text']?.toString() ?? '',
          ),
        ])));
    widgets.add(_section('أسباب النزول', Text(_valueOrEmpty(data['nuzool'], 'لم يُسجّل سبب نزول لهذه الآية في قاعدة البيانات.'))));
    widgets.add(_section('أحكام التجويد', Text(_valueOrEmpty(data['tajweed'], 'لا تتوفر علامات تجويد تفصيلية لهذه الآية في هذه القاعدة.'))));
    widgets.add(_section('إعراب الآية', Text(_valueOrEmpty(data['irab'], 'لا يتوفر إعراب إجمالي لهذه الآية.'))));

    final words = data['words'] as List<dynamic>? ?? const [];
    widgets.add(_section('معاني الكلمات والتحليل الصرفي', words.isEmpty
      ? const Text('لا تتوفر بيانات كلمات لهذه الآية.')
      : Column(children: [for (final item in words) _wordEntry(item as Map)])));

    final qiraat = data['qiraat'] as List<dynamic>? ?? const [];
    widgets.add(_section('القراءات', qiraat.isEmpty
      ? const Text('لا توجد فروق قرائية مسجلة لهذه الآية في هذه القاعدة.')
      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final item in qiraat) _textEntry("الكلمة رقم ${item['wordNo'] ?? '-'}", [
            item['content']?.toString() ?? '', item['note']?.toString() ?? '',
          ].where((value) => value.trim().isNotEmpty).join('\n')),
          const Text('بيانات القراءات تُعرض كما وردت في المصدر، ولا تُغني عن التلقي والمشافهة على يد مقرئ متقن.', style: TextStyle(fontSize: 12)),
        ])));

    final info = data['surahInfo'] as Map? ?? const {};
    final stats = data['surahStats'] as Map? ?? const {};
    final pageFawaed = data['pageFawaed'] as List? ?? const [];
    final parts = [info['surahNameInfo'], info['surahNujoolInfo'], info['surahGoals'], info['surahFadael']]
      .where((value) => value != null && value.toString().trim().isNotEmpty);
    if (parts.isNotEmpty) widgets.add(_section('معلومات السورة ومقاصدها', Text(parts.map((value) => value.toString()).join('\n\n'))));
    if (stats.isNotEmpty) {
      final statLines = <String>[
        if (stats['makkiMadani'] != null) "نوع النزول: ${stats['makkiMadani']}",
        if (stats['revelationSeq'] != null) "ترتيب النزول: ${stats['revelationSeq']}",
        if (stats['ayahCount'] != null) "عدد الآيات: ${stats['ayahCount']}",
        if (stats['wordCount'] != null) "عدد الكلمات: ${stats['wordCount']}",
        if (stats['charCount'] != null) "عدد الحروف: ${stats['charCount']}",
        if (stats['sujud'] != null && stats['sujud'].toString() != '0') "مواضع السجود: ${stats['sujud']}",
      ];
      widgets.add(_section('إحصاءات السورة', Text(statLines.join('\\n'))));
    }
    if (pageFawaed.isNotEmpty) {
      widgets.add(_section('فوائد صفحة المصحف', Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final item in pageFawaed) Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SelectableText(item.toString()),
        )],
      )));
    }
    widgets.addAll(_buildQuranpediaSections());
    widgets.add(const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Text('بيانات التفسير وعلوم القرآن مقدمة من Tafsir Center for Quranic Studies (https://tafsir.net) بترخيص CC BY 4.0.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
    ));
    return widgets;
  }

  List<Widget> _buildQuranpediaSections() {
    final data = _quranpedia;
    if (_supplementBusy && data == null) {
      return [const Card(child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(children: [
          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 12),
          Expanded(child: Text('جارٍ جلب الموضوعات والوقفات والقراءات والبلاغة...')),
        ]),
      ))];
    }
    if (data == null) {
      return [const Card(child: Padding(
        padding: EdgeInsets.all(14),
        child: Text('المحتوى الإضافي غير متاح حالياً. سيُعرض تلقائياً عند توفر الاتصال أو عند وجود نسخة محفوظة.'),
      ))];
    }
    final widgets = <Widget>[];
    widgets.add(_dynamicSection('البلاغة والبيان', data['balagha'], (item) {
      final book = item['book'] is Map ? item['book'] as Map : const {};
      final passages = item['passages'] as List? ?? const [];
      return _textEntry(book['name_ar']?.toString() ?? 'مصدر بلاغي',
        passages.map((p) => p is Map ? p['text']?.toString() ?? '' : '').where((s) => s.isNotEmpty).join('\n\n'));
    }));
    widgets.add(_dynamicSection('التفسير بالمأثور', data['tafsirMathur'], (item) {
      final narrators = item['narrators'] as List? ?? const [];
      final narratorNames = narrators.whereType<Map>().map((n) => n['name_ar']?.toString() ?? '').where((n) => n.isNotEmpty).join('، ');
      final takhrij = item['takhrij'] as List? ?? const [];
      final body = [item['text']?.toString() ?? '', if (narratorNames.isNotEmpty) 'الرواة: $narratorNames', ...takhrij.map((v) => 'التخريج: $v')].where((v) => v.isNotEmpty).join('\\n\\n');
      return _textEntry(item['type_ar']?.toString() ?? 'أثر مروي', body);
    }));
    widgets.add(_dynamicSection('الموضوعات القرآنية', data['topics'], (item) {
      final parent = item['parent'] is Map ? item['parent']['name_ar']?.toString() : null;
      return _textEntry(item['name_ar']?.toString() ?? 'موضوع', parent == null ? '' : 'التصنيف: $parent');
    }));
    widgets.add(_dynamicSection('مصادر إضافية لأسباب النزول', data['asbab'], _bookEntry));
    widgets.add(_dynamicSection('الوقف والابتداء', data['waqf'], _bookEntry));
    widgets.add(_dynamicSection('الناسخ والمنسوخ', data['abrogation'], _bookEntry));
    widgets.add(_dynamicSection('مناسبات الآيات والسور', data['munasabah'], _bookEntry));
    widgets.add(_dynamicSection('الأمثال القرآنية', data['parables'], _bookEntry));
    widgets.add(_dynamicSection('الوقفات التدبرية', data['reflections'], (item) {
      final author = item['author_ar']?.toString();
      final source = item['source'] is Map ? item['source']['name_ar']?.toString() : null;
      final title = [author, source].where((value) => value != null && value.isNotEmpty).join(' — ');
      return _textEntry(title.isEmpty ? 'وقفة تدبرية' : title, item['text']?.toString() ?? item['content']?.toString() ?? '');
    }));
    widgets.add(_dynamicSection('معاني الكلمات وغريب القرآن', data['wordMeanings'], (item) {
      final book = item['book'] is Map ? item['book']['name_ar']?.toString() : 'مصدر المعاني';
      final words = item['words'] as List? ?? const [];
      return _textEntry(book ?? 'مصدر المعاني', words.whereType<Map>().map((w) =>
        "${w['text'] ?? ''}: ${w['meaning'] ?? ''}").join('\n'));
    }));
    widgets.add(_dynamicSection('التحليل الصرفي والجذور', data['wordAnalysis'], (item) {
      final segments = item['segments'] as List? ?? const [];
      final details = <String>[
        if (item['root'] != null) "الجذر: ${item['root']}",
        if (item['lemma'] != null) "المدخل المعجمي: ${item['lemma']}",
        ...segments.whereType<Map>().map((segment) => segment['description_ar']?.toString() ?? '').where((text) => text.isNotEmpty),
      ];
      return _textEntry(item['text']?.toString() ?? 'كلمة', details.join('\\n'));
    }));
    widgets.add(_dynamicSection('الإعراب النحوي التفصيلي', data['syntax'], (item) {
      final words = item['words'] as List? ?? const [];
      final lines = <String>[];
      for (final word in words.whereType<Map>()) {
        final tokens = word['tokens'] as List? ?? const [];
        for (final token in tokens.whereType<Map>()) {
          lines.add("${word['text'] ?? ''} — ${token['part_of_speech_ar'] ?? ''}"
            "${token['relation_ar'] == null ? '' : '، ${token['relation_ar']}'}");
        }
      }
      return _textEntry('تحليل الجملة', lines.join('\n'));
    }));
    widgets.add(_dynamicSection('القراءات العشر', data['qiraahs'], (item) {
      final readings = item['readings'] as List? ?? const [];
      final lines = <String>[];
      for (final reading in readings.whereType<Map>()) {
        lines.add(reading['text']?.toString() ?? '');
        final riwayahs = reading['riwayahs'] as List? ?? const [];
        for (final riwayah in riwayahs.whereType<Map>()) {
          lines.add("— ${riwayah['name_ar'] ?? riwayah['riwayah'] ?? ''}");
        }
      }
      return _textEntry(item['word']?.toString() ?? 'موضع القراءة', lines.join('\n'));
    }));
    widgets.add(_dynamicSection('الآيات المتشابهة', data['mutashabihat'], (item) {
      final kind = item['kind']?.toString();
      final label = kind == 'similar' ? 'متشابه قريب' : kind == 'identical' ? 'مطابق' : 'عبارة مشتركة';
      final title = item['text']?.toString() ?? item['phrase']?.toString() ?? 'نظير قرآني';
      return _textEntry('$title — $label', item['key']?.toString() ?? item['ayahs']?.toString() ?? item['description']?.toString() ?? '');
    }));
    widgets.add(const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Text('المصادر الإضافية: الموسوعة القرآنية Quranpedia. التحليل الصرفي من Quranic Arabic Corpus؛ تُحفظ النتائج التي سبق جلبها لتتاح لاحقاً دون اتصال.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
    ));
    return widgets;
  }

  Widget _bookEntry(Map item) {
    final book = item['book'] is Map ? item['book'] as Map : const {};
    final passages = item['passages'] as List? ?? const [];
    return _textEntry(book['name_ar']?.toString() ?? 'كتاب',
      passages.whereType<Map>().map((p) => p['text']?.toString() ?? '').where((s) => s.isNotEmpty).join('\n\n'));
  }

  Widget _dynamicSection(String title, dynamic raw, Widget Function(Map item) builder) {
    final items = raw is List ? raw.whereType<Map>().toList() : <Map>[];
    if (items.isEmpty) return const SizedBox.shrink();
    return _section(title, Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final item in items) builder(item)],
    ));
  }

  String _valueOrEmpty(dynamic value, String fallback) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  Widget _section(String title, Widget child) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
        const SizedBox(height: 10), child,
      ],
    )),
  );

  Widget _textEntry(String title, String content) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 4), SelectableText(content),
    ]),
  );

  Widget _wordEntry(Map item) {
    final details = <String>[];
    for (final key in ['meaning', 'root', 'sarf', 'irab']) {
      final value = item[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) {
        final label = switch (key) {
          'meaning' => 'المعنى', 'root' => 'الجذر', 'sarf' => 'الصرف', _ => 'الإعراب',
        };
        details.add('$label: $value');
      }
    }
    return ListTile(
      contentPadding: EdgeInsets.zero, dense: true,
      title: Text(item['word']?.toString() ?? '', textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      subtitle: Text(details.isEmpty ? 'لا توجد تفاصيل إضافية' : details.join('\n')),
    );
  }
}
