import 'package:flutter/material.dart';
import 'quran_study_database.dart';
import 'quran_study_screen.dart';

class QuranMeaningSearchScreen extends StatefulWidget {
  const QuranMeaningSearchScreen({super.key});

  @override
  State<QuranMeaningSearchScreen> createState() => _QuranMeaningSearchScreenState();
}

class _QuranMeaningSearchScreenState extends State<QuranMeaningSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _installed = false;
  bool _checking = true;
  bool _busy = false;
  double _progress = 0;
  String? _error;
  List<Map<String, Object?>> _results = const [];

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final installed = await QuranStudyDatabase.isInstalled();
    if (!mounted) return;
    setState(() { _installed = installed; _checking = false; });
  }

  Future<void> _download() async {
    setState(() { _busy = true; _error = null; _progress = 0; });
    try {
      await QuranStudyDatabase.download(onProgress: (received, total) {
        if (!mounted) return;
        setState(() { _progress = total > 0 ? (received / total).clamp(0.0, 1.0).toDouble() : 0; });
      });
      if (!mounted) return;
      setState(() { _installed = true; _busy = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _busy = false; _error = error.toString(); });
    }
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.length < 2) {
      setState(() => _error = 'اكتب كلمتين أو أكثر للبحث.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      final results = await QuranStudyDatabase.searchByMeaning(query);
      if (!mounted) return;
      setState(() { _results = results; _busy = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = error.toString(); _busy = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('البحث بالمعنى')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            TextField(
              controller: _controller,
              textDirection: TextDirection.rtl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _installed ? _search() : null,
              decoration: const InputDecoration(
                labelText: 'اكتب معنى أو كلمة من شرح المفردات',
                hintText: 'مثال: الرحمة، الهداية، النجاة',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 10),
            if (_checking) const LinearProgressIndicator()
            else if (!_installed)
              SizedBox(width: double.infinity, child: FilledButton.icon(
                onPressed: _busy ? null : _download,
                icon: const Icon(Icons.download_for_offline),
                label: const Text('تنزيل قاعدة البحث المحلي (214 ميغابايت)'),
              ))
            else
              SizedBox(width: double.infinity, child: FilledButton.icon(
                onPressed: _busy ? null : _search,
                icon: const Icon(Icons.search),
                label: const Text('ابحث دون إنترنت'),
              )),
            if (_busy) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: _installed ? null : (_progress == 0 ? null : _progress)),
              if (!_installed) Text('\${(_progress * 100).round()}%'),
            ],
            if (_error != null)
              Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          ]),
        ),
        const Divider(height: 1),
        Expanded(
          child: _results.isEmpty
            ? const Center(child: Text('ستظهر هنا الآيات التي تحتوي معاني كلماتها على عبارة البحث.'))
            : ListView.builder(
                itemCount: _results.length,
                itemBuilder: (context, index) {
                  final item = _results[index];
                  final surah = item['surahNo'] as int;
                  final ayah = item['ayahNo'] as int;
                  return ListTile(
                    title: Text('\${item['word'] ?? ''}  •  سورة $surah، الآية $ayah', textDirection: TextDirection.rtl),
                    subtitle: Text(item['meaning']?.toString() ?? '', maxLines: 3, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => QuranStudyScreen(initialSurah: surah, initialAyah: ayah),
                    )),
                  );
                },
              ),
        ),
      ]),
    );
  }
}
