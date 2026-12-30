import 'package:flutter/material.dart';
import 'quran_study_screen.dart';
import 'quranpedia_study_service.dart';

class QuranTopicsScreen extends StatefulWidget {
  const QuranTopicsScreen({super.key, this.initialQuery = ''});
  final String initialQuery;

  @override
  State<QuranTopicsScreen> createState() => _QuranTopicsScreenState();
}

class _QuranTopicsScreenState extends State<QuranTopicsScreen> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialQuery);
  bool _busy = false;
  String? _error;
  List<Map<String, dynamic>> _topics = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _busy = true; _error = null; });
    try {
      final result = await QuranpediaStudyService.loadTopics(query: _controller.text);
      if (!mounted) return;
      setState(() { _topics = result; _busy = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = error.toString(); _busy = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.initialQuery.isEmpty ? 'الفهرس الموضوعي' : 'الأدعية القرآنية')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _controller,
              textDirection: TextDirection.rtl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(),
              decoration: const InputDecoration(
                hintText: 'ابحث في الموضوعات القرآنية',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            )),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _busy ? null : _load,
              icon: const Icon(Icons.search),
              tooltip: 'بحث',
            ),
          ]),
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null) Padding(
          padding: const EdgeInsets.all(12),
          child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
        Expanded(
          child: _topics.isEmpty
            ? Center(child: Text(_busy ? 'جارٍ تحميل الموضوعات...' : 'لا توجد نتائج محفوظة. اتصل بالإنترنت للبحث أول مرة.'))
            : ListView.separated(
                itemCount: _topics.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final topic = _topics[index];
                  final parent = topic['parent'] is Map ? topic['parent']['name_ar']?.toString() : null;
                  final ayahs = topic['ayahs']?.toString() ?? '';
                  final firstAyah = RegExp(r'(\d+):(\d+)').firstMatch(ayahs);
                  return ListTile(
                    title: Text(topic['name_ar']?.toString() ?? 'موضوع قرآني'),
                    subtitle: Text([
                      if (parent != null) parent,
                      if (ayahs.isNotEmpty) 'مواضع: $ayahs',
                    ].join('\n'), maxLines: 3, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: firstAyah == null ? null : () {
                      final surah = int.parse(firstAyah.group(1)!);
                      final ayah = int.parse(firstAyah.group(2)!);
                      Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => QuranStudyScreen(initialSurah: surah, initialAyah: ayah),
                      ));
                    },
                  );
                },
              ),
        ),
      ]),
    );
  }
}
