import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/content/offline_content.dart';

class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({super.key, this.onOpenReader});

  final VoidCallback? onOpenReader;

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  final _controller = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _loading = false;
  String? _error;

  String _normalize(String value) => value
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  Future<void> _search() async {
    final query = _normalize(_controller.text);
    if (query.length < 2) {
      setState(() {
        _results = [];
        _error = 'اكتب حرفين على الأقل للبحث.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _results = [];
    });
    try {
      final settings = SettingsScope.of(context);
      final relative = OfflineContent.riwayatFiles[settings.riwayah];
      if (relative == null) {
        throw const FormatException('الرواية المختارة غير مدعومة.');
      }
      final raw = await OfflineContent.loadRiwayahJson(settings.riwayah);
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('ملف المصحف غير صالح.');
      }

      final matches = <Map<String, dynamic>>[];
      final pageByAyah = <String, int>{};
      for (final item in decoded) {
        if (item is! Map) continue;
        final text = (item['aya_text'] ?? '').toString();
        if (!_normalize(text).contains(query)) continue;
        final surah = int.tryParse(
          (item['sora'] ?? item['sura_no'])?.toString() ?? '',
        );
        final ayah = int.tryParse(item['aya_no']?.toString() ?? '');
        final page = int.tryParse(
          (item['page'] ?? '').toString().split('-').first.trim(),
        );
        if (surah == null || ayah == null) continue;
        if (page != null) pageByAyah['$surah:$ayah'] = page;
        if (!_normalize(text).contains(query)) continue;
        matches.add({
          'kind': 'quran',
          'source': 'القرآن الكريم',
          'sura': surah,
          'aya': ayah,
          'page': page,
          'text': text,
        });
        if (matches.length == 100) break;
      }

      if (matches.length < 100 && await OfflineContent.hasQuranDatabase()) {
        final libraryMatches = await OfflineContent.searchLibrary(
          query,
          limit: 100 - matches.length,
        );
        matches.addAll(libraryMatches.map((item) => {
          ...item,
          'page': pageByAyah['${item['sura']}:${item['aya']}'],
        }));
      }

      if (!mounted) return;
      setState(() {
        _results = matches;
        _error = matches.isEmpty
            ? 'لم نعثر على نتائج. نزّل مكتبة التفسير وأسباب النزول للبحث فيها.'
            : null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error =
          'تعذر البحث في المكتبة المحلية. تأكد من تنزيل المحتوى ثم أعد المحاولة.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openResult(Map<String, dynamic> item) {
    final page = item['page'] as int?;
    ReadingScope.of(context).setLastPosition(ReadingPosition(
      sura: item['sura'] as int,
      aya: item['aya'] as int,
      page: page,
    ));
    widget.onOpenReader?.call();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: q.background,
        appBar: AppBar(title: const Text('البحث في القرآن وعلومه')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                style: TextStyle(color: q.textStrong),
                decoration: InputDecoration(
                  hintText: 'ابحث في الآيات والتفسير وأسباب النزول',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () {
                    _controller.clear();
                    setState(() { _results = []; _error = null; });
                  }),
                  filled: true,
                  fillColor: q.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: q.border)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(width: double.infinity, child: FilledButton.icon(
                onPressed: _loading ? null : _search,
                icon: const Icon(Icons.search_rounded),
                label: const Text('ابحث'),
              )),
            ),
            const SizedBox(height: 8),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: q.textMuted)),
              ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                itemCount: _results.length,
                separatorBuilder: (_, __) => Divider(color: q.border, height: 1),
                itemBuilder: (context, index) {
                  final item = _results[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    title: Text(
                      item['text'] as String,
                      textAlign: TextAlign.right,
                      style: TextStyle(color: q.textStrong, height: 1.8, fontSize: 17)),
                    subtitle: Text(
                      '${item['source']} • السورة ${toArabicDigits(item['sura'] as int)} • الآية ${toArabicDigits(item['aya'] as int)}',
                      style: TextStyle(color: q.textMuted),
                    ),
                    trailing: Icon(Icons.chevron_left_rounded, color: q.accent),
                    onTap: () => _openResult(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
