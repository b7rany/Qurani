import 'package:material_ui/material_ui.dart';

import '../../core/audio/offline_audio_store.dart';
import '../../core/content/offline_content.dart';
import '../../core/format/arabic_numbers.dart';
import '../../core/quran/mushaf_image_store.dart';
import '../../core/theme/app_colors.dart';

class ContentLibraryScreen extends StatefulWidget {
  const ContentLibraryScreen({super.key});

  @override
  State<ContentLibraryScreen> createState() => _ContentLibraryScreenState();
}

class _ContentLibraryScreenState extends State<ContentLibraryScreen> {
  bool _busy = false;
  String _status = 'القرآن والتفاسير مدمجة داخل التطبيق';
  double? _progress;
  bool _quranReady = false;
  bool _hafsReady = false;
  bool _madinahReady = false;
  int _mushafBytes = 0;
  int _libraryBytes = 0;
  int _audioBytes = 0;
  int _audioCount = 0;
  String? _verificationReport;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final madinah = await MushafImageStore.isReady();
    final quran = await OfflineContent.hasQuranDatabase();
    final hafs = await OfflineContent.hasRiwayah('حفص عن عاصم');
    final mushafBytes = await MushafImageStore.totalSizeBytes();
    final libraryBytes = await OfflineContent.libraryStorageBytes();
    final audioBytes = await OfflineAudioStore.totalSizeBytes();
    final audioCount = await OfflineAudioStore.downloadedFilesCount();
    if (!mounted) return;
    setState(() {
      _madinahReady = madinah;
      _quranReady = quran;
      _hafsReady = hafs;
      _mushafBytes = mushafBytes;
      _libraryBytes = libraryBytes;
      _audioBytes = audioBytes;
      _audioCount = audioCount;
    });
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '٠ بايت';
    final mb = bytes / (1024 * 1024);
    if (mb >= 1) return '${mb.toStringAsFixed(1)} م.ب';
    final kb = bytes / 1024;
    return '${kb.toStringAsFixed(0)} ك.ب';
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
        setState(() => _status = 'التحقق من القرآن والتفاسير المدمجة داخل التطبيق');
        await OfflineContent.ensureQuranDatabaseInstalled();
        setState(() =>
            _status = 'تنزيل صور صفحات مصحف المدينة — 604 صفحة');
        void showStatus() {
          if (mounted) setState(() => _status = MushafImageStore.status.value);
        }
        MushafImageStore.status.addListener(showStatus);
        try {
          await MushafImageStore.download(onProgress: (value) {
            if (mounted) setState(() => _progress = value);
          });
        } finally {
          MushafImageStore.status.removeListener(showStatus);
        }
      });

  Future<void> _downloadQuran() =>
      _run('تنزيل القرآن والتفاسير وأسباب النزول', () async {
        await OfflineContent.downloadQuranLibrary(onProgress: _onProgress);
      });

  Future<void> _verifyLibraries() =>
      _run('التحقق من سلامة المكتبات', () async {
        final summary = await OfflineContent.verifyLibrarySummary();
        final mushafPages = await MushafImageStore.completedPages();
        if (!mounted) return;
        setState(() {
          _verificationReport =
              'النص القرآني: ${toArabicDigits(summary['hafsAyahs'] as int)} آية • '
              'الميسر: ${toArabicDigits(summary['moyassar'] as int)} • '
              'المختصر: ${toArabicDigits(summary['mukhtasar'] as int)} • '
              'أسباب النزول: ${toArabicDigits(summary['asbab'] as int)} • '
              'صور صفحات المصحف: ${toArabicDigits(mushafPages)} / ٦٠٤';
        });
      });

  Future<void> _clearMushaf() =>
      _run('حذف صفحات المصحف المنزّلة', () async {
        await MushafImageStore.clearAll();
      });

  Future<void> _clearAudio() =>
      _run('حذف التلاوات المنزّلة', () async {
        await OfflineAudioStore.clearAll();
      });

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
                    'المحتوى القرآني مدمج داخل التطبيق',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'القرآن الكريم برواية حفص، والتفسير الميسر والمختصر، وأسباب النزول مدمجة في التطبيق وتعمل دون إنترنت. صور صفحات مصحف المدينة تُنزّل عند الطلب، ثم تعمل دون إنترنت.',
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
                label: const Text('تنزيل صور صفحات المصحف الـ604'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const SizedBox(height: 14),
            _contentCard(
              q,
              icon: Icons.menu_book_rounded,
              title: 'القرآن الكريم — حفص عن عاصم',
              description:
                  'النص القرآني الكامل المعتمد على حفص عن عاصم، مع التحقق من عدد الآيات وبيانات الصفحات والسطور.',
              ready: _hafsReady,
              status: _hafsReady ? 'مدمج داخل التطبيق — يعمل دون إنترنت' : 'ملف القرآن المدمج غير متوفر',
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
              status: _quranReady ? 'مدمج داخل التطبيق — يعمل دون إنترنت' : 'قاعدة المحتوى المدمجة غير متوفرة',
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
                      _madinahReady ? 'جاهز للقراءة دون إنترنت' : 'لم يُنزّل بعد',
                      style: TextStyle(color: q.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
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
                          backgroundColor: q.tintB,
                          child: Icon(Icons.storage_rounded, color: q.accent),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'إدارة مساحة التخزين والتحقق',
                            style: TextStyle(
                              color: q.textStrong,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'قاعدة التفسير وأسباب النزول: ${_formatBytes(_libraryBytes)}',
                      style: TextStyle(color: q.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'صور صفحات المصحف المنزّلة: ${_formatBytes(_mushafBytes)}',
                      style: TextStyle(color: q.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'التلاوات الصوتية (${toArabicDigits(_audioCount)} سورة): ${_formatBytes(_audioBytes)}',
                      style: TextStyle(color: q.textMuted, fontSize: 12),
                    ),
                    if (_verificationReport != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: q.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: q.border),
                        ),
                        child: Text(
                          _verificationReport!,
                          style: TextStyle(color: q.textStrong, fontSize: 12, height: 1.5),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _verifyLibraries,
                        icon: const Icon(Icons.verified_outlined),
                        label: const Text('التحقق من سلامة المكتبات'),
                      ),
                    ),
                    if (_mushafBytes > 0) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: _busy ? null : _clearMushaf,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('حذف صفحات المصحف المنزّلة'),
                        ),
                      ),
                    ],
                    if (_audioBytes > 0) ...[
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: _busy ? null : _clearAudio,
                          icon: const Icon(Icons.delete_sweep_outlined),
                          label: const Text('حذف التلاوات المنزّلة'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'الصفحات التي يكتمل تنزيلها تبقى محفوظة على الهاتف. إذا انقطع الاتصال، أعد الضغط على التنزيل ليستكمل إن كان الخادم يدعم ذلك. بعد اكتمال التنزيل تعمل المكتبة دون إنترنت. لا تحذف بيانات التطبيق حتى لا تفقد المكتبة المحلية.',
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
                  onPressed: _busy || ready ? null : onPressed,
                  icon: Icon(
                    ready ? Icons.refresh_rounded : Icons.download_rounded,
                  ),
                  label: Text(
                    ready ? 'مدمج داخل التطبيق' : 'غير متوفر في هذه النسخة',
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
