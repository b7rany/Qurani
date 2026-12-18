import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/quran/quran_source.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/empty_state.dart';
import '../tafsir/tafsir_screen.dart';

/// قارئ المصحف. يقرأ من [QuranSource]؛ وطالما لا يوجد مصدر موثق مرتبط
/// يعرض حالة فارغة صادقة ولا يعرض أي نص.
class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  bool _initialized = false;
  int _page = 1;
  String? _loadedKey;
  Future<List<AyahRecord>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _page = ReadingScope.of(context).lastPosition?.page ?? 1;
    }
  }

  void _ensureLoaded(SettingsController s, ReadingController r) {
    final key = '${s.riwayah}|${s.edition}|$_page';
    if (key == _loadedKey) return;
    _loadedKey = key;
    _future = r.source.loadPage(riwayah: s.riwayah, edition: s.edition, page: _page);
  }

  @override
  Widget build(BuildContext context) {
    final s = SettingsScope.of(context);
    final r = ReadingScope.of(context);
    _ensureLoaded(s, r);
    return Scaffold(
      appBar: AppBar(
        title: Text('${s.edition} — ${s.riwayah}', style: const TextStyle(fontSize: 16)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<AyahRecord>>(
              future: _future,
              builder: (context, snapshot) => _buildBody(context, snapshot, s, r),
            ),
          ),
          _PageBar(
            page: _page,
            onPrevious: _page > 1 ? () => setState(() => _page--) : null,
            onNext: () => setState(() => _page++),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, AsyncSnapshot<List<AyahRecord>> snapshot, SettingsController s, ReadingController r) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      final unavailable = snapshot.error is QuranSourceUnavailable;
      return EmptyState(
        icon: unavailable ? Icons.verified_outlined : Icons.error_outline_rounded,
        title: unavailable ? 'نص المصحف قيد الربط بمصدر موثق' : 'تعذر تحميل الصفحة',
        message: unavailable
            ? 'لن يُعرض أي نص قبل اعتماد ملف موثق يحدد الطبعة والرواية وحقوق الاستخدام.'
            : 'حاول مرة أخرى بعد قليل.',
      );
    }
    final ayat = snapshot.data ?? const <AyahRecord>[];
    if (ayat.isEmpty) {
      return const EmptyState(
        icon: Icons.menu_book_rounded,
        title: 'لا توجد آيات',
        message: 'هذه الصفحة غير متوفرة في المصدر الحالي.',
      );
    }
    final q = context.q;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'اضغط على الآية لحفظ موضعك، واضغط مطولاً لإضافة علامة.',
            textAlign: TextAlign.center,
            style: TextStyle(color: q.textMuted, fontSize: 12),
          ),
        ),
        for (final ayah in ayat) _AyahTile(ayah: ayah, page: _page, settings: s, reading: r),
      ],
    );
  }
}

class _AyahTile extends StatelessWidget {
  const _AyahTile({required this.ayah, required this.page, required this.settings, required this.reading});

  final AyahRecord ayah;
  final int page;
  final SettingsController settings;
  final ReadingController reading;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final bookmarked = reading.isBookmarked(ayah.sura, ayah.aya);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: bookmarked ? q.tintB : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            reading.setLastPosition(ReadingPosition(sura: ayah.sura, aya: ayah.aya, page: page));
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) =>
              TafsirScreen(initialSurah: ayah.sura, initialAyah: ayah.aya)));
          },
          onLongPress: () => reading.toggleBookmark(ayah.sura, ayah.aya, page: page),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bookmarked) ...[
                  Icon(Icons.bookmark_rounded, color: q.accent, size: 20),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    '${ayah.text} (${toArabicDigits(ayah.aya)})',
                    textAlign: TextAlign.justify,
                    style: TextStyle(color: q.textStrong, fontSize: 24, height: settings.lineHeight),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageBar extends StatelessWidget {
  const _PageBar({required this.page, required this.onPrevious, required this.onNext});

  final int page;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Material(
      color: q.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: onPrevious,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('السابقة'),
              ),
              Text('صفحة ${toArabicDigits(page)}', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
              TextButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('التالية'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
