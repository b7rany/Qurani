import 'package:material_ui/material_ui.dart';

import '../../core/content/offline_content.dart';

class HadithLibraryScreen extends StatefulWidget {
  const HadithLibraryScreen({super.key, required this.collection});
  final String collection;

  @override
  State<HadithLibraryScreen> createState() => _HadithLibraryScreenState();
}

class _HadithLibraryScreenState extends State<HadithLibraryScreen> {
  final _search = TextEditingController();
  List<Map<String, Object?>> _items = [];
  bool _loading = false;
  bool _available = true;
  String? _error;
  bool _installing = false;
  double? _installProgress;
  String _installStatus = '';
  int _offset = 0;
  static const _pageSize = 100;

  String get _collectionId => widget.collection == 'صحيح البخاري' ? 'bukhari' : 'muslim';

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) { _offset = 0; _items = []; }
    });
    try {
      final result = await OfflineContent.searchHadith(
        collectionId: _collectionId,
        query: _search.text,
        limit: _pageSize,
        offset: reset ? 0 : _offset,
      );
      if (!mounted) return;
      setState(() {
        _available = true;
        _items = [..._items, ...result];
        _offset = _items.length;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _available = false;
          _error ??= 'مكتبة الحديث غير منزّلة. نزّلها مرة واحدة لتعمل دون إنترنت.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _install() async {
    if (_installing) return;
    setState(() {
      _installing = true;
      _installProgress = null;
      _installStatus = 'جارٍ التنزيل...';
      _error = null;
    });
    try {
      await OfflineContent.downloadHadithLibrary(
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() => _installProgress =
              total == null || total <= 0 ? null : (received / total).clamp(0.0, 1.0));
        },
        onStatus: (status) {
          if (mounted) setState(() { _installStatus = status; _installProgress = null; });
        },
      );
      if (!mounted) return;
      setState(() => _installing = false);
      await _load(reset: true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _installing = false;
        _error = 'تعذر تنزيل الصحيحين: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBukhari = _collectionId == 'bukhari';
    final subtitle = isBukhari ? 'الإمام محمد بن إسماعيل البخاري' : 'الإمام مسلم بن الحجاج';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.collection), centerTitle: true),
        body: _available
            ? Column(children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: const Color(0xFF124B3D), borderRadius: BorderRadius.circular(20)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.menu_book_rounded, color: Color(0xFFE7C98A), size: 32),
                    const SizedBox(height: 9),
                    Text(widget.collection, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(subtitle, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    const Text('النص العربي مع البحث والتصفح. راجع بيانات المصدر والطبعة من صفحة المصادر.',
                      style: TextStyle(color: Colors.white, height: 1.6, fontSize: 12)),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _load(reset: true),
                    decoration: InputDecoration(
                      hintText: 'ابحث في نص الحديث أو الكتاب أو الرقم',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () { _search.clear(); _load(reset: true); },
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
                Expanded(
                  child: _loading && _items.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          itemCount: _items.length + 1,
                          itemBuilder: (context, index) {
                            if (index == _items.length) {
                              if (_items.isEmpty) return const Center(child: Text('لا توجد نتائج.'));
                              return Padding(
                                padding: const EdgeInsets.all(14),
                                child: OutlinedButton(
                                  onPressed: _loading ? null : () => _load(),
                                  child: Text(_loading ? 'جارٍ التحميل...' : 'تحميل المزيد'),
                                ),
                              );
                            }
                            final item = _items[index];
                            final number = item['hadith_number']?.toString() ?? '';
                            final reference = item['reference']?.toString() ?? '';
                            final text = item['text_ar']?.toString() ?? '';
                            return Card(
                              elevation: 0,
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('ترتيب $number',
                                    style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w900)),
                                  if (reference.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(reference, style: Theme.of(context).textTheme.bodySmall),
                                  ],
                                  const SizedBox(height: 10),
                                  SelectableText(text, style: const TextStyle(fontSize: 17, height: 1.9)),
                                ]),
                              ),
                            );
                          },
                        ),
                ),
              ])
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.cloud_download_outlined, size: 42),
                    const SizedBox(height: 12),
                    Text(_error ?? 'المحتوى غير متاح', textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    if (_installing) ...[
                      LinearProgressIndicator(value: _installProgress),
                      const SizedBox(height: 8),
                      Text(_installStatus, textAlign: TextAlign.center),
                    ] else
                      FilledButton.icon(
                        onPressed: _install,
                        icon: const Icon(Icons.download_rounded),
                        label: const Text('تنزيل البخاري ومسلم مرة واحدة'),
                      ),
                  ]),
                ),
              ),
      ),
    );
  }
}
