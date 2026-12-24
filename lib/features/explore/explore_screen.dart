import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../content/content_library_screen.dart';
import '../memorization/memorized_screen.dart';
import '../progress/progress_screen.dart';
import '../reader/reader_screen.dart';
import '../reciters/reciters_screen.dart';
import '../sciences/quran_sciences_screen.dart';
import '../search/quran_search_screen.dart';
import '../tafsir/tafsir_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final items = <_ExploreItem>[
      _ExploreItem('التفسير', 'الميسر والمختصر', Icons.auto_stories_rounded, q.tintA,
          () => _open(context, const TafsirScreen())),
      _ExploreItem('أسباب النزول', 'السياق وأسباب ورود الآيات', Icons.menu_book_rounded, q.tintB,
          () => _open(context, const TafsirScreen())),
      _ExploreItem('علوم القرآن', 'التجويد وغريب القرآن والمباحث', Icons.school_rounded, q.tintC,
          () => _open(context, const QuranSciencesScreen())),
      _ExploreItem('الفهارس والموضوعات', 'الوصول إلى السور والآيات', Icons.category_rounded, q.tintA,
          () => _open(context, QuranSearchScreen(onOpenReader: () => _open(context, const ReaderScreen())))),
      _ExploreItem('البحث في القرآن', 'ابحث في النص والتفسير', Icons.search_rounded, q.tintB,
          () => _open(context, QuranSearchScreen(onOpenReader: () => _open(context, const ReaderScreen())))),
      _ExploreItem('الحفظ والمراجعة', 'آيات الحفظ والختمات', Icons.bookmark_added_rounded, q.tintC,
          () => _open(context, MemorizedScreen(onOpenReader: () => _open(context, const ReaderScreen())))),
      _ExploreItem('المصاحف والتنزيلات', 'إدارة المحتوى دون إنترنت', Icons.cloud_download_rounded, q.tintA,
          () => _open(context, const ContentLibraryScreen())),
      _ExploreItem('الاستماع للقراء', 'اختر القارئ والسورة', Icons.headphones_rounded, q.tintB,
          () => _open(context, const RecitersScreen())),
      _ExploreItem('متابعة التقدم', 'وردك وموضع قراءتك', Icons.insights_rounded, q.tintC,
          () => _open(context, ProgressScreen(onOpenReader: () => _open(context, const ReaderScreen())))),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('استكشف', style: TextStyle(color: q.textStrong, fontSize: 28, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text('كل ما تحتاجه للقراءة والتدبر والحفظ في مكان واحد', style: TextStyle(color: q.textMuted, height: 1.5)),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _ExploreCard(item: items[index]),
                childCount: items.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreItem {
  const _ExploreItem(this.title, this.subtitle, this.icon, this.color, this.onTap);
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({required this.item});
  final _ExploreItem item;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: item.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: q.surface.withValues(alpha: .78), borderRadius: BorderRadius.circular(14)),
                child: Icon(item.icon, color: q.accent, size: 24),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w900, fontSize: 14)),
                const SizedBox(height: 5),
                Text(item.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: q.textMuted, fontSize: 11, height: 1.4)),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
