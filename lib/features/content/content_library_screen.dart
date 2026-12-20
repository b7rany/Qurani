import 'package:material_ui/material_ui.dart';

import '../../core/content/offline_content.dart';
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
  bool _hadithReady = false;
  int _riwayatReady = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final quran = await OfflineContent.hasQuranDatabase();
    final hadith = await OfflineContent.hasHadithDatabase();
    var riwayat = 0;
    for (final item in riwayatOptions) {
      if (await OfflineContent.hasRiwayah(item.$1)) riwayat++;
    }
    if (!mounted) return;
    setState(() {
      _quranReady = quran;
      _hadithReady = hadith;
      _riwayatReady = riwayat;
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

  Future<void> _downloadAllRiwayat() => _run('تنزيل الروايات', () async {
    var completed = 0;
    for (final item in riwayatOptions) {
      setState(() => _status = 'تنزيل ${item.$1} (${completed + 1}/${riwayatOptions.length})');
      await OfflineContent.downloadRiwayah(item.$1, onProgress: _onProgress);
      completed++;
    }
  });

  Future<void> _downloadCompleteLibrary() => _run('تنزيل المكتبة الكاملة', () async {
    for (var index = 0; index < riwayatOptions.length; index++) {
      final item = riwayatOptions[index];
      setState(() => _status = 'تنزيل الرواية ${item.$1} (${index + 1}/${riwayatOptions.length})');
      await OfflineContent.downloadRiwayah(item.$1, onProgress: _onProgress);
    }
    setState(() => _status = 'تنزيل القرآن والتفاسير وأسباب النزول');
    await OfflineContent.downloadQuranLibrary(onProgress: _onProgress);
    setState(() => _status = 'تنزيل صحيح البخاري وصحيح مسلم');
    await OfflineContent.downloadHadithLibrary(onProgress: _onProgress);
  });

  Future<void> _downloadQuran() => _run('تنزيل القرآن والتفاسير وأسباب النزول',
      () => OfflineContent.downloadQuranLibrary(onProgress: _onProgress));

  Future<void> _downloadHadith() => _run('تنزيل الصحيحين',
      () => OfflineContent.downloadHadithLibrary(onProgress: _onProgress));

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
                  Text('بعد اكتمال التنزيل ستعمل الروايات والتفاسير وأسباب النزول والصحيحان دون اتصال بالإنترنت.',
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
                label: const Text('تنزيل المكتبة كاملة دفعة واحدة'),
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
              title: 'الروايات القرآنية الثماني',
              description: 'حفص، ورش، قالون، شعبة، الدوري، السوسي، البزي، قنبل. ملفات مستقلة من بيانات مجمع الملك فهد. الحجم التقريبي 22 MB.',
              ready: _riwayatReady == riwayatOptions.length,
              status: '$_riwayatReady من ${riwayatOptions.length} روايات',
              onPressed: _downloadAllRiwayat,
            ),
            const SizedBox(height: 12),
            _contentCard(
              q,
              icon: Icons.auto_stories_rounded,
              title: 'القرآن والتفاسير وأسباب النزول',
              description: 'قاعدة محلية تشمل التفسير الميسر، المختصر، السعدي، ابن كثير، الطبري، البغوي، و201 موضعاً من أسباب النزول. الحجم التقريبي 234 MB.',
              ready: _quranReady,
              status: _quranReady ? 'تم التنزيل والتحقق' : 'لم يتم التنزيل',
              onPressed: _downloadQuran,
            ),
            const SizedBox(height: 12),
            _contentCard(
              q,
              icon: Icons.library_books_rounded,
              title: 'صحيح البخاري وصحيح مسلم',
              description: 'صحيح البخاري (7,481 حديثاً) وصحيح مسلم (7,733 حديثاً) بحسب مجموعة البيانات المقابَلة، مع فهرسة الكتب والأبواب والنص العربي والبحث. الحجم التقريبي 225 MB.',
              ready: _hadithReady,
              status: _hadithReady ? 'تم التنزيل والتحقق' : 'لم يتم التنزيل',
              onPressed: _downloadHadith,
            ),
            const SizedBox(height: 18),
            Text('يمكن تنزيل المكتبة كاملة بالزر أعلاه أو تنزيل كل قسم على حدة. يتطلب التنزيل اتصالاً مستقراً ومساحة تخزين كافية. لا تحذف بيانات التطبيق بعد التنزيل حتى لا تفقد المكتبة المحلية.',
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
