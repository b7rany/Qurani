import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/quran/quran_source.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../content/content_library_screen.dart';
import '../tafsir/tafsir_screen.dart';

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
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _page = ReadingScope.of(context).lastPosition?.page ?? 1;
    }
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _ensureLoaded(SettingsController settings, ReadingController reading) {
    final key = '${settings.riwayah}|${settings.edition}|$_page';
    if (key == _loadedKey) return;
    _disposeRecognizers();
    _loadedKey = key;
    _future = reading.source.loadPage(
      riwayah: settings.riwayah,
      edition: settings.edition,
      page: _page,
    );
  }

  void _openTafsir(BuildContext context, AyahRecord ayah, ReadingController reading) {
    reading.setLastPosition(ReadingPosition(sura: ayah.sura, aya: ayah.aya, page: _page));
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TafsirScreen(initialSurah: ayah.sura, initialAyah: ayah.aya),
    ));
  }

  String _fontFamily(String riwayah) => switch (riwayah) {
    'حفص عن عاصم' => 'QuranHafs',
    'ورش عن نافع' => 'QuranWarsh',
    'قالون عن نافع' => 'QuranQaloon',
    'شعبة عن عاصم' => 'QuranShouba',
    'الدوري عن أبي عمرو' => 'QuranDoori',
    'السوسي عن أبي عمرو' => 'QuranSoosi',
    'البزي عن ابن كثير' => 'QuranBazzi',
    'قنبل عن ابن كثير' => 'QuranQumbul',
    _ => 'QuranHafs',
  };


  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    final reading = ReadingScope.of(context);
    _ensureLoaded(settings, reading);
    return Scaffold(
      appBar: AppBar(
        title: Text('${settings.edition} — ${settings.riwayah}', style: const TextStyle(fontSize: 15)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<AyahRecord>>(
              future: _future,
              builder: (context, snapshot) => _buildBody(context, snapshot, settings, reading),
            ),
          ),
          _PageBar(
            page: _page,
            onPrevious: _page > 1 ? () => setState(() => _page--) : null,
            onNext: _page < 604 ? () => setState(() => _page++) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncSnapshot<List<AyahRecord>> snapshot,
    SettingsController settings,
    ReadingController reading,
  ) {
    final q = context.q;
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      final unavailable = snapshot.error is QuranSourceUnavailable;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(unavailable ? Icons.cloud_download_outlined : Icons.error_outline_rounded,
                  size: 48, color: q.accent),
              const SizedBox(height: 12),
              Text(
                unavailable ? 'نزّل ملف الرواية أولاً' : 'تعذر تحميل الصفحة',
                style: TextStyle(color: q.textStrong, fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                unavailable
                    ? 'بعد تنزيل الرواية المختارة ستعمل صفحات المصحف دون اتصال بالإنترنت.'
                    : 'تحقق من ملف الرواية ثم أعد المحاولة.',
                textAlign: TextAlign.center,
                style: TextStyle(color: q.textMuted, height: 1.7),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const ContentLibraryScreen(),
                )),
                icon: const Icon(Icons.download_rounded),
                label: const Text('فتح مكتبة التنزيل'),
              ),
            ],
          ),
        ),
      );
    }

    final ayat = snapshot.data ?? const <AyahRecord>[];
    if (ayat.isEmpty) {
      return Center(
        child: Text('لا توجد آيات في الصفحة ${toArabicDigits(_page)}',
            style: TextStyle(color: q.textMuted)),
      );
    }

    _disposeRecognizers();
    final spans = <InlineSpan>[];
    for (final ayah in ayat) {
      final recognizer = TapGestureRecognizer()
        ..onTap = () => _openTafsir(context, ayah, reading);
      _recognizers.add(recognizer);
      spans.add(TextSpan(
        text: '${ayah.text} ',
        recognizer: recognizer,
        style: TextStyle(color: q.textStrong),
      ));
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openTafsir(context, ayah, reading),
          onLongPress: () {
            reading.toggleBookmark(ayah.sura, ayah.aya, page: _page);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم تحديث المحفوظات')),
            );
          },
          child: Text(
            '۝${toArabicDigits(ayah.aya)} ',
            style: TextStyle(color: q.gold, fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
      ));
      if (ayat.indexOf(ayah) < ayat.length - 1) {
        final next = ayat[ayat.indexOf(ayah) + 1];
        final missingLines = next.lineStart - ayah.lineEnd;
        if (missingLines > 0) spans.add(TextSpan(text: '\n' * missingLines));
      }
    }

    final quranFont = _fontFamily(settings.riwayah);
    if (settings.pageMode) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: AspectRatio(
              aspectRatio: 0.72,
              child: Container(
                padding: const EdgeInsets.fromLTRB(17, 18, 17, 16),
                decoration: BoxDecoration(
                  color: q.surface,
                  border: Border.all(color: q.gold, width: 2),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    Row(children: [
                      Expanded(child: Divider(color: q.gold.withValues(alpha: 0.7))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text('المصحف الشريف',
                          style: TextStyle(color: q.gold, fontWeight: FontWeight.w900, fontSize: 12)),
                      ),
                      Expanded(child: Divider(color: q.gold.withValues(alpha: 0.7))),
                    ]),
                    const SizedBox(height: 10),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Text.rich(
                          TextSpan(children: spans),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                            fontFamily: quranFont,
                            color: q.textStrong,
                            fontSize: 18 * settings.fontScale,
                            height: 1.55,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Divider(color: q.gold.withValues(alpha: 0.7)),
                    Text('صفحة ${toArabicDigits(_page)}',
                      style: TextStyle(color: q.textMuted, fontSize: 11, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(13, 14, 13, 18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
        decoration: BoxDecoration(
          color: q.surface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: q.gold.withValues(alpha: 0.8), width: 2),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.045), blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Row(children: [
              Expanded(child: Divider(color: q.gold.withValues(alpha: 0.65))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('المصحف الشريف', style: TextStyle(color: q.gold, fontWeight: FontWeight.w900)),
              ),
              Expanded(child: Divider(color: q.gold.withValues(alpha: 0.65))),
            ]),
            const SizedBox(height: 15),
            Text.rich(
              TextSpan(children: spans),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: quranFont,
                color: q.textStrong,
                fontSize: 22 * settings.fontScale,
                height: settings.lineHeight,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 16),
            Divider(color: q.gold.withValues(alpha: 0.65)),
            Text(
              'صفحة ${toArabicDigits(_page)}',
              style: TextStyle(color: q.textMuted, fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 5),
            Text(
              'اضغط نص الآية للتفسير، ورقمها لإضافتها إلى المحفوظات',
              style: TextStyle(color: q.textMuted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageBar extends StatelessWidget {
  const _PageBar({required this.page, required this.onPrevious, required this.onNext});

  final int page;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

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
              Text('صفحة ${toArabicDigits(page)}',
                  style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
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
