import 'package:material_ui/material_ui.dart';

import '../../core/content/offline_content.dart';
import '../../core/quran/mushaf_svg_store.dart';
import '../../core/theme/app_colors.dart';

class ContentLibraryScreen extends StatefulWidget {
  const ContentLibraryScreen({super.key});

  @override
  State<ContentLibraryScreen> createState() => _ContentLibraryScreenState();
}

class _ContentLibraryScreenState extends State<ContentLibraryScreen> {
  static const List<List<int>> _mushafRanges = [
    [1, 100],
    [101, 200],
    [201, 300],
    [301, 400],
    [401, 500],
    [501, 604],
  ];

  bool _busy = false;
  String _status = 'المحتوى غير منزّل بعد';
  double? _progress;
  bool _quranReady = false;
  bool _hafsReady = false;
  bool _madinahReady = false;
  bool _hadithReady = false;
  List<int> _chunkCompleted = List<int>.filled(6, 0);
  int? _activeChunk;
  double? _chunkProgress;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final results = await Future.wait<int>(
      _mushafRanges.map(
        (range) => MushafSvgStore.completedPagesInRange(range[0], range[1]),
      ),
    );
    final quran = await OfflineContent.hasQuranDatabase();
    final hafs = await OfflineContent.hasRiwayah('حفص عن عاصم');
    final hadith = await OfflineContent.hasHadithDatabase();
    if (!mounted) return;
    setState(() {
      _chunkCompleted = results;
      _madinahReady = results.fold<int>(0, (sum, value) => sum + value) ==
          MushafSvgStore.pageCount;
      _quranReady = quran;
      _hafsReady = hafs;
      _hadithReady = hadith;
    });
  }

  Future<void> _run(String label, Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = 'جارٍ $label';
      _progress = null;
    });
    try {
      await action();
      if (!mounted) return;
      setState(() {
        _status = 'اكتمل $label بنجاح';
        _progress = 1;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'تعذر إكمال العملية: $error';
        _progress = null;
      });
    } finally {
      if (mounted) {
        await _refresh();
        if (mounted) setState(() => _busy = false);
      }
    }
  }

  DownloadProgress get _onProgress => (received, total) {
        if (!mounted) return;
        setState(() => _progress = total == null || total <= 0
            ? null
            : (received / total).clamp(0.0, 1.0));
      };

  Future<void> _downloadCompleteLibrary() =>
      _run('تنزيل المكتبة الكاملة', () async {
        setState(() => _status = 'التحقق من القرآن الكريم — حفص عن عاصم');
        if (!await OfflineContent.hasRiwayah('حفص عن عاصم')) {
          await OfflineContent.downloadRiwayah(
            'حفص عن عاصم',
            onProgress: _onProgress,
          );
        }
        setState(() =>
            _status = 'تنزيل القرآن والتفسير الميسر والمختصر وأسباب النزول');
        await OfflineContent.downloadQuranLibrary(onProgress: _onProgress);
        setState(() =>
            _status = 'تنزيل صفحات مصحف المدينة — 604 صفحة على دفعات قابلة للاستكمال');
        await MushafSvgStore.download(onProgress: (done, total) {
          if (mounted) setState(() => _progress = done / total);
        });
        setState(() =>
            _status = 'تنزيل صحيح البخاري وصحيح مسلم والتحقق من الأحاديث');
        await OfflineContent.downloadHadithLibrary(
          onProgress: _onProgress,
          onStatus: (status) {
            if (mounted) setState(() => _status = status);
          },
        );
      });

  Future<void> _downloadQuran() =>
      _run('تنزيل القرآن والتفاسير وأسباب النزول', () async {
        await OfflineContent.downloadQuranLibrary(onProgress: _onProgress);
      });

  Future<void> _downloadMushafChunk(int index) async {
    final range = _mushafRanges[index];
    final total = range[1] - range[0] + 1;
    setState(() {
      _activeChunk = index;
      _chunkProgress = _chunkCompleted[index] / total;
    });
    await _run('تنزيل صفحات المصحف ${range[0]}–${range[1]}', () async {
      await MushafSvgStore.downloadRange(
        startPage: range[0],
        endPage: range[1],
        onProgress: (done, chunkTotal) {
          if (!mounted) return;
          setState(() {
            _chunkCompleted[index] = done;
            _chunkProgress = done / chunkTotal;
            _status = 'الجزء ${index + 1}: اكتمل $done من $chunkTotal صفحة';
          });
        },
      );
    });
    if (mounted) {
      setState(() {
        _activeChunk = null;
        _chunkProgress = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: q.background,
        appBar: AppBar(
          title: const Text('المكتبة دون إنترنت'),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF155B43), Color(0xFF0A382C)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.cloud_download_rounded,
                      color: Color(0xFFE7CF97), size: 34),
                  SizedBox(height: 10),
                  Text(
                    'نزّل المحتوى مرة واحدة',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'بعد اكتمال التنزيل سيعمل القرآن برواية حفص ومصحف المدينة والتفسيران وأسباب النزول دون اتصال بالإنترنت.',
                    style: TextStyle(
                      color: Color(0xFFE8D9B8),
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _statusCard(q),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy ? null : _downloadCompleteLibrary,
                icon: const Icon(Icons.download_for_offline_rounded),
                label: const Text('تنزيل المكتبة الكاملة للعمل دون إنترنت'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _contentCard(
              q,
              icon: Icons.menu_book_rounded,
              title: 'القرآن الكريم — حفص عن عاصم',
              description:
                  'النص القرآني الكامل المعتمد على حفص عن عاصم، مع التحقق من عدد الآيات وبيانات الصفحات والسطور.',
              ready: _hafsReady,
              status: _hafsReady ? 'تم التنزيل والتحقق' : 'لم يتم التنزيل',
              onPressed: () => _run('تنزيل القرآن — حفص عن عاصم', () async {
                await OfflineContent.downloadRiwayah(
                  'حفص عن عاصم',
                  onProgress: _onProgress,
                );
              }),
            ),
            const SizedBox(height: 12),
            _contentCard(
              q,
              icon: Icons.auto_stories_rounded,
              title: 'القرآن والتفاسير وأسباب النزول',
              description:
                  'قاعدة محلية تشمل التفسير الميسر، والتفسير المختصر، وأسباب النزول الموثقة.',
              ready: _quranReady,
              status: _quranReady ? 'تم التنزيل والتحقق' : 'لم يتم التنزيل',
              onPressed: _downloadQuran,
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              color: q.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: q.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: q.tintA,
                          child: Icon(Icons.auto_awesome_rounded,
                              color: q.accent),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'مصحف المدينة — 604 صفحة',
                            style: TextStyle(
                              color: q.textStrong,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Icon(
                          _madinahReady
                              ? Icons.check_circle_rounded
                              : Icons.cloud_download_outlined,
                          color: _madinahReady ? Colors.green : q.textMuted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'قسّمنا التنزيل إلى ستة أجزاء مستقلة. كل جزء يحفظ الصفحات المكتملة والملفات الجزئية، ويمكنك إيقافه أو الخروج ثم استكماله لاحقاً دون إعادة الصفحات المنزّلة.',
                      style: TextStyle(
                        color: q.textMuted,
                        height: 1.6,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_chunkCompleted.fold<int>(0, (sum, value) => sum + value)} من 604 صفحة مكتملة • نحو 432 ميجابايت إجمالاً',
                      style: TextStyle(
                        color: _madinahReady ? Colors.green : q.gold,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List<Widget>.generate(
                      _mushafRanges.length,
                      (index) => _mushafChunkCard(q, index),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _contentCard(
              q,
              icon: Icons.menu_book_rounded,
              title: 'صحيح البخاري وصحيح مسلم',
              description:
                  'تنزيل النصين والتحقق من بصمة الحزمة وعدد الأحاديث، ثم حفظهما في قاعدة محلية للبحث والتصفح دون اتصال.',
              ready: _hadithReady,
              status: _hadithReady ? 'تم تنزيل الصحيحين والتحقق' : 'لم يتم التنزيل',
              onPressed: () => _run('تنزيل الصحيحين', () async {
                await OfflineContent.downloadHadithLibrary(
                  onProgress: _onProgress,
                );
              }),
            ),
            const SizedBox(height: 18),
            Text(
              'الصفحات التي يكتمل تنزيلها تبقى محفوظة على الهاتف. إذا انقطع الاتصال، أعد تشغيل الجزء نفسه وسيبدأ من الصفحات الناقصة والبيانات الجزئية المحفوظة. بعد اكتمال التنزيل تعمل المكتبة دون إنترنت. لا تحذف بيانات التطبيق حتى لا تفقد المكتبة المحلية.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: q.textMuted,
                fontSize: 11,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mushafChunkCard(QuraniColors q, int index) {
    final range = _mushafRanges[index];
    final total = range[1] - range[0] + 1;
    final done = _chunkCompleted[index];
    final ready = done == total;
    final active = _activeChunk == index && _busy;
    final progress = active ? _chunkProgress : done / total;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: q.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: q.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'الجزء ${index + 1}: الصفحات ${range[0]}–${range[1]}',
                    style: TextStyle(
                      color: q.textStrong,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  '$done/$total',
                  style: TextStyle(
                    color: ready ? Colors.green : q.textMuted,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _busy || ready
                    ? null
                    : () => _downloadMushafChunk(index),
                icon: Icon(
                  ready ? Icons.check_circle : Icons.download_rounded,
                  size: 18,
                ),
                label: Text(
                  ready
                      ? 'اكتمل هذا الجزء'
                      : active
                          ? 'جارٍ التنزيل...'
                          : done == 0
                              ? 'تنزيل الجزء ${index + 1}'
                              : 'استكمال الجزء ${index + 1}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusCard(QuraniColors q) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: q.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: q.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _status,
              style: TextStyle(
                color: q.textStrong,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (_busy) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(value: _progress),
            ],
            if (!_busy && _progress == 1) ...[
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 18),
                  SizedBox(width: 6),
                  Text('تم بنجاح'),
                ],
              ),
            ],
          ],
        ),
      );

  Widget _contentCard(
    QuraniColors q, {
    required IconData icon,
    required String title,
    required String description,
    required bool ready,
    required String status,
    required VoidCallback onPressed,
  }) =>
      Card(
        elevation: 0,
        color: q.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: q.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: q.tintA,
                    child: Icon(icon, color: q.accent),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: q.textStrong,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Icon(
                    ready
                        ? Icons.check_circle_rounded
                        : Icons.cloud_download_outlined,
                    color: ready ? Colors.green : q.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                description,
                style: TextStyle(
                  color: q.textMuted,
                  height: 1.6,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                status,
                style: TextStyle(
                  color: ready ? Colors.green : q.gold,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy ? null : onPressed,
                  icon: Icon(
                    ready ? Icons.refresh_rounded : Icons.download_rounded,
                  ),
                  label: Text(
                    ready ? 'إعادة التحقق والتنزيل' : 'تنزيل هذا القسم',
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
