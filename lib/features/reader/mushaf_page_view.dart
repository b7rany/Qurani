import 'package:material_ui/material_ui.dart';

import '../../core/quran/mushaf_store.dart';
import '../../core/quran/quran_source.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../tafsir/tafsir_screen.dart';

/// Displays downloaded Madinah Mushaf pages and uses bundled Quran text for
/// any page that has not been downloaded yet.
class MushafPageView extends StatefulWidget {
  const MushafPageView({
    super.key,
    required this.page,
    required this.onPageChanged,
    required this.fallback,
  });

  final int page;
  final ValueChanged<int> onPageChanged;
  final Widget fallback;

  @override
  State<MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<MushafPageView> {
  late final PageController _controller;
  bool _busy = false;
  int _completed = 0;
  double _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.page - 1);
    _refresh();
  }

  @override
  void didUpdateWidget(covariant MushafPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page && _controller.hasClients) {
      final current = _controller.page?.round();
      if (current != widget.page - 1) {
        _controller.jumpToPage(widget.page - 1);
      }
    }
  }

  Future<void> _refresh() async {
    final count = await MushafStore.completedPages();
    if (!mounted) return;
    setState(() => _completed = count);
  }

  Future<void> _download() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await MushafStore.download(onProgress: (value) {
        if (mounted) setState(() => _progress = value);
      });
      await _refresh();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
      await _refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openAyahPicker(int page) async {
    final reading = ReadingScope.of(context);
    final settings = SettingsScope.of(context);
    final ayatFuture = reading.source.loadPage(
      riwayah: settings.riwayah,
      edition: settings.edition,
      page: page,
    );
    final selected = await showModalBottomSheet<AyahRecord>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.q.surface,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.72,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'آيات الصفحة $page',
                        style: TextStyle(
                          color: context.q.textStrong,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'إغلاق',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<AyahRecord>>(
                  future: ayatFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError || snapshot.data == null) {
                      return const Center(
                        child: Text('تعذر تحميل آيات هذه الصفحة. تحقق من تنزيل بيانات المصحف.'),
                      );
                    }
                    final ayat = snapshot.data!;
                    if (ayat.isEmpty) {
                      return const Center(child: Text('لا توجد آيات مسجلة لهذه الصفحة.'));
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 18),
                      itemCount: ayat.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final ayah = ayat[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: context.q.surfaceAlt,
                            child: Text(
                              ayah.aya.toString(),
                              style: TextStyle(
                                color: context.q.textStrong,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          title: Text('السورة ${ayah.sura} · الآية ${ayah.aya}'),
                          subtitle: Text(
                            ayah.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                          ),
                          onTap: () => Navigator.pop(sheetContext, ayah),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    reading.setLastPosition(
      ReadingPosition(sura: selected.sura, aya: selected.aya, page: page),
    );
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TafsirScreen(
        initialSurah: selected.sura,
        initialAyah: selected.aya,
      ),
    ));
  }

  Widget _ayahPickerButton(int page) {
    return Positioned(
      bottom: 18,
      right: 16,
      child: Material(
        color: context.q.accent,
        borderRadius: BorderRadius.circular(24),
        elevation: 3,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _openAyahPicker(page),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, color: Colors.white, size: 18),
                SizedBox(width: 7),
                Text('آيات الصفحة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_completed < MushafStore.pageCount) _downloadBanner(context),
        Expanded(
          child: _completed == 0
              ? Stack(
                  fit: StackFit.expand,
                  children: [widget.fallback, _ayahPickerButton(widget.page)],
                )
              : ColoredBox(
                  color: const Color(0xFFF4EBD8),
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: MushafStore.pageCount,
                    onPageChanged: widget.onPageChanged,
                    itemBuilder: (context, index) {
                      final page = index + 1;
                      return Stack(
                        fit: StackFit.expand,
                        children: [_QcfPage(page: page), _ayahPickerButton(page)],
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _downloadBanner(BuildContext context) {
    final q = context.q;
    return Material(
      color: q.surfaceAlt,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: q.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'مصحف المدينة — 604 صفحة. يُنزّل مرة واحدة ثم يعمل دون إنترنت.',
                    style: TextStyle(
                      color: q.textMuted,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_busy) ...[
              LinearProgressIndicator(
                value: _progress,
              ),
              const SizedBox(height: 5),
              Text(
                '${(_progress * 100).round()}%',
                style: TextStyle(color: q.textMuted, fontSize: 11),
              ),
            ] else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _download,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('تنزيل المصحف كاملاً'),
                ),
              ),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}

const List<String> _suraNames = [
  'الفاتحة',
  'البقرة',
  'آل عمران',
  'النساء',
  'المائدة',
  'الأنعام',
  'الأعراف',
  'الأنفال',
  'التوبة',
  'يونس',
  'هود',
  'يوسف',
  'الرعد',
  'إبراهيم',
  'الحجر',
  'النحل',
  'الإسراء',
  'الكهف',
  'مريم',
  'طه',
  'الأنبياء',
  'الحج',
  'المؤمنون',
  'النور',
  'الفرقان',
  'الشعراء',
  'النمل',
  'القصص',
  'العنكبوت',
  'الروم',
  'لقمان',
  'السجدة',
  'الأحزاب',
  'سبأ',
  'فاطر',
  'يس',
  'الصافات',
  'ص',
  'الزمر',
  'غافر',
  'فصلت',
  'الشورى',
  'الزخرف',
  'الدخان',
  'الجاثية',
  'الأحقاف',
  'محمد',
  'الفتح',
  'الحجرات',
  'ق',
  'الذاريات',
  'الطور',
  'النجم',
  'القمر',
  'الرحمن',
  'الواقعة',
  'الحديد',
  'المجادلة',
  'الحشر',
  'الممتحنة',
  'الصف',
  'الجمعة',
  'المنافقون',
  'التغابن',
  'الطلاق',
  'التحريم',
  'الملك',
  'القلم',
  'الحاقة',
  'المعارج',
  'نوح',
  'الجن',
  'المزمل',
  'المدثر',
  'القيامة',
  'الإنسان',
  'المرسلات',
  'النبأ',
  'النازعات',
  'عبس',
  'التكوير',
  'الانفطار',
  'المطففين',
  'الانشقاق',
  'البروج',
  'الطارق',
  'الأعلى',
  'الغاشية',
  'الفجر',
  'البلد',
  'الشمس',
  'الليل',
  'الضحى',
  'الشرح',
  'التين',
  'العلق',
  'القدر',
  'البينة',
  'الزلزلة',
  'العاديات',
  'القارعة',
  'التكاثر',
  'العصر',
  'الهمزة',
  'الفيل',
  'قريش',
  'الماعون',
  'الكوثر',
  'الكافرون',
  'النصر',
  'المسد',
  'الإخلاص',
  'الفلق',
  'الناس',
];

class _QcfPage extends StatefulWidget {
  const _QcfPage({required this.page});
  final int page;

  @override
  State<_QcfPage> createState() => _QcfPageState();
}

class _QcfPageState extends State<_QcfPage> {
  late final Future<List<MushafGlyph>> _glyphs = MushafStore.loadPage(widget.page);

  Widget _glyph(String code, int font) => Text(
        code,
        textDirection: TextDirection.rtl,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: MushafStore.fontFamily(font),
          fontSize: 60,
          height: 1.8,
          color: Colors.black,
        ),
      );

  Widget _line(List<MushafGlyph> glyphs) {
    final first = glyphs.first;
    if (first.type == 6) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text('سورة ${_suraNames[first.sura - 1]}',
            style: const TextStyle(fontFamily: 'QuranHafs', fontSize: 54, color: Colors.black)),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      children: [
        if (first.type == 8)
          for (var code = 0xFC41; code <= 0xFC44; code++) _glyph(String.fromCharCode(code), 1)
        else
          for (final g in glyphs)
            if (g.code.isNotEmpty)
              GestureDetector(
                onLongPress: g.aya == 0
                    ? null
                    : () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => TafsirScreen(initialSurah: g.sura, initialAyah: g.aya),
                        )),
                child: _glyph(g.code, widget.page),
              ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MushafGlyph>>(
      future: _glyphs,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('تعذر عرض الصفحة: ${snapshot.error}'));
        final data = snapshot.data;
        if (data == null) return const Center(child: CircularProgressIndicator());
        final lines = <int, List<MushafGlyph>>{};
        for (final g in data) {
          (lines[g.line] ??= []).add(g);
        }
        return InteractiveViewer(
          maxScale: 5,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [for (final line in lines.values) _line(line)],
              ),
            ),
          ),
        );
      },
    );
  }
}
