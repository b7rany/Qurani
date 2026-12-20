import 'package:material_ui/material_ui.dart';

import '../../core/content/offline_content.dart';
import '../../core/quran/mushaf_pdf_store.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';

class ContentLibraryScreen extends StatefulWidget {
  const ContentLibraryScreen({super.key});

  @override
  State<ContentLibraryScreen> createState() => _ContentLibraryScreenState();
}

class _ContentLibraryScreenState extends State<ContentLibraryScreen> {
  bool _busy = false;
  String _status = 'المحتوى غير منزّل بعد';
  double? _progress;
  bool _quranReady = false;
  bool _hafsReady = false;
  bool _mushafReady = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final quran = await OfflineContent.hasQuranDatabase();
    final hafs = await OfflineContent.hasRiwayah('حفص عن عاصم');
    final mushaf = await MushafPdfStore.existingFile('حفص عن عاصم') != null;
    if (!mounted) return;
    setState(() {
      _quranReady = quran;
      _hafsReady = hafs;
      _mushafReady = mushaf;
    });
  }

  Future<void> _run(String label, Future<void> Function() action) async {
    if (_busy) return;
    setState(() { _busy = true; _status = 'جارٍ $label'; _progress = null; });
    try {
      await action();
      if (!mounted) return;
      setState(() { _status = 'اكتمل $label بنجاح'; _progress = 1; });
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'تعذر إكمال العملية: $error';
        _progress = null;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  DownloadProgress get _onProgress => (received, total) {
    if (!mounted) return;
    setState(() => _progress = total == null || total <= 0
        ? null
        : (received / total).clamp(0.0, 1.0));
  };

  Future<void> _downloadCompleteLibrary() => _run('تنزيل مكتبة القرآن', () async {
    setState(() => _status = 'تنزيل رواية حفص عن عاصم');
    await OfflineContent.downloadRiwayah('حفص عن عاصم', onProgress: _onProgress);
    setState(() => _status = 'تنزيل القرآن والتفسير الميسر والمختصر وأسباب النزول');
    await OfflineContent.downloadQuranLibrary(onProgress: _onProgress);
    setState(() => _status = 'تنزيل صفحات مصحف المدينة النبوية');
    await MushafPdfStore.download('حفص عن عاصم', onProgress: _onProgress);
  });

  Future<void> _downloadQuran() => _run('تنزيل القرآن والتفاسير وأسباب النزول',
      () => OfflineContent.downloadQuranLibrary(onProgress: _onProgress));

  Future<void> _downloadMushaf() => _run('تنزيل صفحات مصحف المدينة',
      () => MushafPdfStore.download('حفص عن عاصم', onProgress: _onProgress).then((_) {}));

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: q.background,
        appBar: AppBar(title: const Text('المكتبة دون إنترنت'), centerTitle: true),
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
                  Icon(Icons.cloud_download_rounded, color: Color(0xFFE7CF97), size: 34),
                  SizedBox(height: 10),
                  Text('نزّل المحتوى مرة واحدة', style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
                  SizedBox(height: 6),
                  Text('بعد اكتمال التنزيل سيعمل القرآن برواية حفص ومصحف المدينة والتفسيران وأسباب النزول دون اتصال بالإنترنت.',
                    style: TextStyle(color: Color(0xFFE8D9B8), height: 1.7)),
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
                label: const Text('تنزيل مكتبة القرآن كاملة دفعة واحدة'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _contentCard(
              q,
              icon: Icons.menu_book_rounded,
              title: 'رواية حفص عن عاصم',
              description: 'النص القرآني الكامل برواية حفص، مع التحقق من عدد الآيات وبيانات الصفحات والسطور.',
              ready: _hafsReady,
              status: _hafsReady ? 'تم التنزيل والتحقق' : 'لم يتم التنزيل',
              onPressed: () => _run('تنزيل رواية حفص عن عاصم',
                  () => OfflineContent.downloadRiwayah('حفص عن عاصم', onProgress: _onProgress)),
            ),
            const SizedBox(height: 12),
            _contentCard(
              q,
              icon: Icons.auto_stories_rounded,
              title: 'القرآن والتفاسير وأسباب النزول',
              description: 'قاعدة محلية تشمل التفسير الميسر، والتفسير المختصر، وأسباب النزول الموثقة.',
              ready: _quranReady,
              status: _quranReady ? 'تم التنزيل والتحقق' : 'لم يتم التنزيل',
              onPressed: _downloadQuran,
            ),
            const SizedBox(height: 12),
            _contentCard(
              q,
              icon: Icons.picture_as_pdf_rounded,
              title: 'مصحف المدينة النبوية — 604 صفحات',
              description: 'صفحات المصحف الأصلية برواية حفص، مع التكبير والتنقل بين الصفحات دون إنترنت بعد التنزيل.',
              ready: _mushafReady,
              status: _mushafReady ? 'تم تنزيل المصحف' : 'لم يتم التنزيل',
              onPressed: _downloadMushaf,
            ),
            const SizedBox(height: 18),
            Text('يمكن تنزيل المكتبة كاملة بالزر أعلاه أو تنزيل حفص والتفاسير ومصحف المدينة كل قسم على حدة. كتب الحديث مؤجلة حالياً. يتطلب التنزيل اتصالاً مستقراً ومساحة تخزين كافية. لا تحذف بيانات التطبيق بعد التنزيل حتى لا تفقد المكتبة المحلية.',
              textAlign: TextAlign.center,
              style: TextStyle(color: q.textMuted, fontSize: 11, height: 1.6)),
          ],
        ),
      ),
    );
  }

  Widget _statusCard(QuraniColors q) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: q.surface, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: q.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(_status, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
      if (_busy) ...[
        const SizedBox(height: 10),
        LinearProgressIndicator(value: _progress),
      ],
      if (!_busy && _progress == 1) ...[
        const SizedBox(height: 8),
        const Row(children: [Icon(Icons.check_circle, color: Colors.green, size: 18), SizedBox(width: 6), Text('تم بنجاح')]),
      ],
    ]),
  );

  Widget _contentCard(
    QuraniColors q, {
    required IconData icon,
    required String title,
    required String description,
    required bool ready,
    required String status,
    required VoidCallback onPressed,
  }) => Card(
    elevation: 0,
    color: q.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: q.border),
    ),
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(backgroundColor: q.tintA, child: Icon(icon, color: q.accent)),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: TextStyle(
            color: q.textStrong, fontWeight: FontWeight.w900, fontSize: 15))),
          Icon(ready ? Icons.check_circle_rounded : Icons.cloud_download_outlined,
            color: ready ? Colors.green : q.textMuted),
        ]),
        const SizedBox(height: 10),
        Text(description, style: TextStyle(color: q.textMuted, height: 1.6, fontSize: 12)),
        const SizedBox(height: 9),
        Text(status, style: TextStyle(color: ready ? Colors.green : q.gold,
          fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: _busy ? null : onPressed,
          icon: Icon(ready ? Icons.refresh_rounded : Icons.download_rounded),
          label: Text(ready ? 'إعادة التحقق والتنزيل' : 'تنزيل هذا القسم'),
        )),
      ]),
    ),
  );
}
