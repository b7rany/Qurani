import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/quran_drawer.dart';
import '../bookmarks/bookmarks_screen.dart';
import '../content/content_library_screen.dart';
import '../memorization/memorized_screen.dart';
import '../mushaf/mushaf_screen.dart';
import '../progress/progress_screen.dart';
import '../reader/reader_screen.dart';
import '../reciters/reciters_screen.dart';
import '../sciences/quran_sciences_screen.dart';
import '../search/quran_search_screen.dart';
import '../settings/settings_screen.dart';
import '../tafsir/tafsir_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openMenu() => _scaffoldKey.currentState?.openDrawer();

  void _openMushaf() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MushafScreen(
        onOpenMenu: _openMenu,
        onOpenSettings: _openSettings,
      ),
    ));
  }

  void _openReader() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ReaderScreen()),
    );
  }

  void _openTafsir() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TafsirScreen()),
    );
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuranSearchScreen(onOpenReader: _openReader),
      ),
    );
  }

  void _openMemorized() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemorizedScreen(onOpenReader: _openReader),
      ),
    );
  }

  void _onDrawerSelected(DrawerDestination destination) {
    switch (destination) {
      case DrawerDestination.mushaf:
        _openReader();
        break;
      case DrawerDestination.content:
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const ContentLibraryScreen(),
        ));
        break;
      case DrawerDestination.settings:
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const SettingsScreen(),
        ));
        break;
      case DrawerDestination.sources:
        showSourcesDialog(context);
        break;
      case DrawerDestination.tafsir:
        _openTafsir();
        break;
      case DrawerDestination.sciences:
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const QuranSciencesScreen(),
        ));
        break;
      case DrawerDestination.reciters:
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const RecitersScreen(),
        ));
        break;
      case DrawerDestination.memorize:
        _openMemorized();
        break;
      case DrawerDestination.search:
        _openSearch();
        break;
    }
  }

  void _openListening() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const RecitersScreen(),
    ));
  }

  void _openSciences() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const QuranSciencesScreen(),
    ));
  }

  void _openBookmarks() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BookmarksScreen(onOpenReader: _openReader),
    ));
  }

  void _openProgress() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ProgressScreen(onOpenReader: _openReader),
    ));
  }

  void _openSettings() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const SettingsScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: q.background,
        drawer: QuraniDrawer(onSelected: _onDrawerSelected),
        body: SafeArea(child: _homePage),
      ),
    );
  }

  Widget get _homePage {
    final q = context.q;
    final reading = ReadingScope.of(context);
    final last = reading.lastPosition;

    final sections = <_HomeSection>[
      _HomeSection(
        title: 'القرآن الكريم قراءة',
        subtitle: 'اقرأ من المصحف الشريف',
        icon: Icons.menu_book_rounded,
        tint: q.tintA,
        onTap: _openMushaf,
      ),
      _HomeSection(
        title: 'القرآن الكريم استماع',
        subtitle: 'استمع إلى التلاوات',
        icon: Icons.headphones_rounded,
        tint: q.tintB,
        onTap: _openListening,
      ),
      _HomeSection(
        title: 'التفسير',
        subtitle: 'تدبّر معاني الآيات',
        icon: Icons.auto_stories_rounded,
        tint: q.tintC,
        onTap: _openTafsir,
      ),
      _HomeSection(
        title: 'أسباب النزول',
        subtitle: 'تعرف سياق نزول الآيات',
        icon: Icons.history_edu_rounded,
        tint: q.tintB,
        onTap: _openTafsir,
      ),
      _HomeSection(
        title: 'علوم القرآن',
        subtitle: 'موضوعات وعلوم قرآنية',
        icon: Icons.school_rounded,
        tint: q.tintA,
        onTap: _openSciences,
      ),
      _HomeSection(
        title: 'المؤشرات والفهارس',
        subtitle: 'السور والمواضع والفهارس',
        icon: Icons.grid_view_rounded,
        tint: q.tintC,
        onTap: _openProgress,
      ),
      _HomeSection(
        title: 'البحث القرآني',
        subtitle: 'ابحث عن آية أو كلمة',
        icon: Icons.search_rounded,
        tint: q.tintB,
        onTap: _openSearch,
      ),
      _HomeSection(
        title: 'الحفظ والمحفوظات',
        subtitle: 'علاماتك ومواضع حفظك',
        icon: Icons.bookmark_rounded,
        tint: q.tintA,
        onTap: _openMemorized,
      ),
      _HomeSection(
        title: 'الإعدادات',
        subtitle: 'خصص تجربة قرآني',
        icon: Icons.settings_rounded,
        tint: q.tintC,
        onTap: _openSettings,
      ),
    ];

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
            child: Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: _openMenu,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: q.heroGreen,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: q.gold.withValues(alpha: .8)),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Color(0xFFF0DFBD),
                      size: 29,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'السلام عليكم ورحمة الله',
                        style: TextStyle(color: q.textMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'قرآني',
                        style: TextStyle(
                          color: q.textStrong,
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'الإعدادات',
                  onPressed: _openSettings,
                  icon: Icon(Icons.tune_rounded, color: q.textMuted),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 14),
            child: InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: _openSearch,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
                decoration: BoxDecoration(
                  color: q.surface,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: q.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: q.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'ابحث في القرآن الكريم',
                        style: TextStyle(color: q.textMuted, fontSize: 13),
                      ),
                    ),
                    Icon(Icons.arrow_back_ios_new_rounded,
                        size: 15, color: q.textMuted),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [q.heroGreen, q.heroGreen.withValues(alpha: .82)],
                ),
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: q.gold.withValues(alpha: .45)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_stories_rounded,
                      color: Color(0xFFEAD7AE), size: 27),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'متابعة القراءة',
                          style: TextStyle(
                            color: Color(0xFFEAD7AE),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          last == null
                              ? 'ابدأ رحلتك مع القرآن الكريم'
                              : 'السورة ${toArabicDigits(last.sura)}  •  الآية ${toArabicDigits(last.aya)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _openReader,
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 11),
            child: Row(
              children: [
                Text(
                  'أقسام التطبيق',
                  style: TextStyle(
                    color: q.textStrong,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                Text(
                  'اختر القسم الذي تريد',
                  style: TextStyle(color: q.textMuted, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _SectionTile(section: sections[index]),
              childCount: sections.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 9,
              mainAxisSpacing: 10,
              childAspectRatio: .82,
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeSection {
  const _HomeSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final VoidCallback onTap;
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({required this.section});

  final _HomeSection section;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Material(
      color: q.surface,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: section.onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.fromLTRB(5, 12, 5, 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: q.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 51,
                height: 51,
                decoration: BoxDecoration(
                  color: section.tint,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(section.icon, color: q.accent, size: 27),
              ),
              const SizedBox(height: 9),
              Text(
                section.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: q.textStrong,
                  fontSize: 11,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                section.subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: q.textMuted,
                  fontSize: 8,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
