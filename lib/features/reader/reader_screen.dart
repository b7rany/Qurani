import 'package:material_ui/material_ui.dart';

import 'mushaf_page_view.dart';
import 'quran_text_page.dart';
import '../mushaf/quran_index_screen.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/quran/mushaf_store.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  bool _initialized = false;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    MushafStore.restoreSelection().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _page = (ReadingScope.of(context).lastPosition?.page ?? 1)
          .clamp(1, 604)
          .toInt();
    }
  }

  void _setPage(int page) {
    final next = page.clamp(1, 604).toInt();
    if (mounted && next != _page) setState(() => _page = next);
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    // صفحات المصحف تعمل دائماً دون إنترنت من النص المخزّن داخل التطبيق.
    final textPager = QuranPagePager(page: _page, onPageChanged: _setPage);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          settings.pageMode
              ? MushafStore.current.name
              : '${settings.edition} — ${settings.riwayah}',
          style: const TextStyle(fontSize: 15),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'فهرس السور والأجزاء',
            icon: const Icon(Icons.format_list_numbered_rtl_rounded),
            onPressed: () async {
              final selectedPage = await Navigator.of(context).push<int>(
                MaterialPageRoute<int>(
                  builder: (_) => const QuranIndexScreen(selectPageOnly: true),
                ),
              );
              if (selectedPage != null) _setPage(selectedPage);
            },
          ),
          if (settings.pageMode)
            PopupMenuButton<MushafEdition>(
              tooltip: 'اختيار المصحف',
              icon: const Icon(Icons.library_books_rounded),
              onSelected: (edition) async {
                await MushafStore.select(edition);
                if (mounted) setState(() {});
              },
              itemBuilder: (_) => [
                for (final e in mushafEditions)
                  CheckedPopupMenuItem(
                    value: e,
                    checked: e.id == MushafStore.current.id,
                    child: Text(e.name),
                  ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: settings.pageMode
                ? MushafPageView(
                    key: ValueKey(MushafStore.current.id),
                    page: _page,
                    onPageChanged: _setPage,
                    fallback: textPager,
                  )
                : textPager,
          ),
          _PageBar(
            page: _page,
            onPrevious: _page > 1 ? () => _setPage(_page - 1) : null,
            onNext: _page < 604 ? () => _setPage(_page + 1) : null,
          ),
        ],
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
            children: [
              IconButton(
                tooltip: 'الصفحة السابقة',
                onPressed: onPrevious,
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
              Expanded(
                child: Center(
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: q.surface,
                      border: Border.all(color: q.gold, width: 1.4),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: Text(
                          toArabicDigits(page),
                          style: TextStyle(
                            color: q.textStrong,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'الصفحة التالية',
                onPressed: onNext,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
