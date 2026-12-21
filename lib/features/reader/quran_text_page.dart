import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/quran/quran_source.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../content/content_library_screen.dart';
import '../tafsir/tafsir_screen.dart';

/// يعرض صفحات المصحف الـ 604 بالسحب يميناً ويساراً.
/// النص مخزّن داخل التطبيق نفسه، فتعمل الصفحات دون إنترنت ودون أي تنزيل.
class QuranPagePager extends StatefulWidget {
  const QuranPagePager({
    super.key,
    required this.page,
    required this.onPageChanged,
  });

  final int page;
  final ValueChanged<int> onPageChanged;

  @override
  State<QuranPagePager> createState() => _QuranPagePagerState();
}

class _QuranPagePagerState extends State<QuranPagePager> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(
      initialPage: widget.page.clamp(1, 604).toInt() - 1,
    );
  }

  @override
  void didUpdateWidget(covariant QuranPagePager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page == widget.page || !_controller.hasClients) return;
    final target = widget.page.clamp(1, 604).toInt() - 1;
    final current = (_controller.page ?? target.toDouble()).round();
    if (current != target) {
      _controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PageView.builder(
        controller: _controller,
        itemCount: 604,
        onPageChanged: (index) => widget.onPageChanged(index + 1),
        itemBuilder: (context, index) => QuranTextPage(
          key: ValueKey('quran-page-${index + 1}'),
          page: index + 1,
        ),
      ),
    );
  }
}

class QuranTextPage extends StatefulWidget {
  const QuranTextPage({super.key, required this.page});

  final int page;

  @override
  State<QuranTextPage> createState() => _QuranTextPageState();
}

class _QuranTextPageState extends State<QuranTextPage> {
  String? _loadedKey;
  Future<List<AyahRecord>>? _future;
  final List<TapGestureRecognizer> _recognizers = [];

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

  void _openTafsir(AyahRecord ayah, ReadingController reading) {
    reading.setLastPosition(
      ReadingPosition(sura: ayah.sura, aya: ayah.aya, page: widget.page),
    );
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TafsirScreen(initialSurah: ayah.sura, initialAyah: ayah.aya),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    final reading = ReadingScope.of(context);
    final key = '${settings.riwayah}|${settings.edition}|${widget.page}';
    if (key != _loadedKey) {
      _loadedKey = key;
      _future = reading.source.loadPage(
        riwayah: settings.riwayah,
        edition: settings.edition,
        page: widget.page,
      );
    }
    return FutureBuilder<List<AyahRecord>>(
      future: _future,
      builder: (context, snapshot) =>
          _buildBody(context, snapshot, settings, reading),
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
              Icon(
                unavailable
                    ? Icons.cloud_download_outlined
                    : Icons.error_outline_rounded,
                size: 48,
                color: q.accent,
              ),
              const SizedBox(height: 12),
              Text(
                unavailable ? 'نزّل ملف الرواية أولاً' : 'تعذر تحميل الصفحة',
                style: TextStyle(
                  color: q.textStrong,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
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
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ContentLibraryScreen(),
                  ),
                ),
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
        child: Text(
          'لا توجد آيات في الصفحة ${toArabicDigits(widget.page)}',
          style: TextStyle(color: q.textMuted),
        ),
      );
    }

    _disposeRecognizers();
    final spans = <InlineSpan>[];
    for (var i = 0; i < ayat.length; i++) {
      final ayah = ayat[i];
      final recognizer = TapGestureRecognizer()
        ..onTap = () => _openTafsir(ayah, reading);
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
          key: ValueKey('ayah-marker-${ayah.sura}-${ayah.aya}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _openTafsir(ayah, reading),
          onLongPress: () {
            reading.toggleBookmark(ayah.sura, ayah.aya, page: widget.page);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم تحديث العلامات المرجعية')),
            );
          },
          onDoubleTap: () {
            reading.toggleMemorized(ayah.sura, ayah.aya, page: widget.page);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  reading.isMemorized(ayah.sura, ayah.aya)
                      ? 'أُضيفت الآية إلى آيات الحفظ'
                      : 'أُزيلت الآية من آيات الحفظ',
                ),
              ),
            );
          },
          child: Container(
            width: 29,
            height: 29,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: q.gold, width: 1.2),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                toArabicDigits(ayah.aya),
                style: TextStyle(
                  color: q.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ));
      if (i < ayat.length - 1) {
        final next = ayat[i + 1];
        final missingLines = next.lineStart - ayah.lineEnd;
        if (missingLines > 0) spans.add(TextSpan(text: '\n' * missingLines));
      }
    }

    final quranFont = _fontFamily(settings.riwayah);
    // Fit the complete Mushaf page into the available phone viewport.
    // FittedBox scales the page down when the system font scale or screen
    // dimensions would otherwise make the reader scroll vertically.
    return LayoutBuilder(
      builder: (context, constraints) {
        final pageWidth = (constraints.maxWidth - 20).clamp(1.0, double.infinity).toDouble();
        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: SizedBox(
                width: pageWidth,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  decoration: BoxDecoration(
                    color: q.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: q.gold.withValues(alpha: 0.8),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.045),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(children: [
                        Expanded(child: Divider(color: q.gold.withValues(alpha: 0.65))),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'المصحف الشريف',
                            style: TextStyle(color: q.gold, fontWeight: FontWeight.w900),
                          ),
                        ),
                        Expanded(child: Divider(color: q.gold.withValues(alpha: 0.65))),
                      ]),
                      const SizedBox(height: 12),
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
                      const SizedBox(height: 12),
                      Divider(color: q.gold.withValues(alpha: 0.65)),
                      Text(
                        'صفحة ${toArabicDigits(widget.page)}',
                        style: TextStyle(
                          color: q.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'اضغط الآية للتفسير، مطولاً للعلامة، ومرتين لتسجيل الحفظ',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: q.textMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
