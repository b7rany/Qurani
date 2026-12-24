import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/quran_drawer.dart';
import '../content/content_library_screen.dart';
import '../memorization/memorized_screen.dart';
import '../mushaf/mushaf_screen.dart';
import '../reader/reader_screen.dart';
import '../reciters/reciters_screen.dart';
import '../search/quran_search_screen.dart';
import '../settings/settings_screen.dart';
import '../sciences/quran_sciences_screen.dart';
import '../tafsir/tafsir_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _openReader() => _open(const ReaderScreen());

  void _openSearch() => _open(QuranSearchScreen(onOpenReader: _openReader));

  void _openMemorized() => _open(MemorizedScreen(onOpenReader: _openReader));

  void _openMushaf() => _open(MushafScreen(
        onOpenMenu: () => _scaffoldKey.currentState?.openDrawer(),
        onOpenSettings: () => _open(const SettingsScreen()),
      ));

  void _onDrawerSelected(DrawerDestination destination) {
    switch (destination) {
      case DrawerDestination.mushaf:
        _openMushaf();
        break;
      case DrawerDestination.content:
        _open(const ContentLibraryScreen());
        break;
      case DrawerDestination.settings:
        _open(const SettingsScreen());
        break;
      case DrawerDestination.sources:
        showSourcesDialog(context);
        break;
      case DrawerDestination.tafsir:
        _open(const TafsirScreen());
        break;
      case DrawerDestination.sciences:
        _open(const QuranSciencesScreen());
        break;
      case DrawerDestination.reciters:
        _open(const RecitersScreen());
        break;
      case DrawerDestination.memorize:
        _openMemorized();
        break;
      case DrawerDestination.search:
        _openSearch();
        break;
    }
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
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _header(q)),
              SliverToBoxAdapter(child: _hero(q)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 24),
                sliver: SliverGrid(
                  delegate: SliverChildListDelegate([
                    _SectionTile(
                      title: 'القرآن الكريم قراءة',
                      icon: Icons.menu_book_rounded,
                      onTap: _openMushaf,
                    ),
                    _SectionTile(
                      title: 'القرآن الكريم استماع',
                      icon: Icons.headphones_rounded,
                      onTap: () => _open(const RecitersScreen()),
                    ),
                    _SectionTile(
                      title: 'التفسير',
                      icon: Icons.auto_stories_rounded,
                      onTap: () => _open(const TafsirScreen()),
                    ),
                    _SectionTile(
                      title: 'أسباب النزول',
                      icon: Icons.edit_note_rounded,
                      onTap: () => _open(const TafsirScreen()),
                    ),
                    _SectionTile(
                      title: 'علوم القرآن',
                      icon: Icons.account_balance_rounded,
                      onTap: () => _open(const QuranSciencesScreen()),
                    ),
                    _SectionTile(
                      title: 'المؤشرات والفهارس',
                      icon: Icons.library_books_rounded,
                      onTap: _openSearch,
                    ),
                    _SectionTile(
                      title: 'البحث القرآني',
                      icon: Icons.search_rounded,
                      onTap: _openSearch,
                    ),
                    _SectionTile(
                      title: 'الحفظ والمحفوظات',
                      icon: Icons.bookmark_rounded,
                      onTap: _openMemorized,
                    ),
                    _SectionTile(
                      title: 'الإعدادات',
                      icon: Icons.settings_rounded,
                      onTap: () => _open(const SettingsScreen()),
                    ),
                  ]),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: .88,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(QuraniColors q) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'الإعدادات',
            onPressed: () => _open(const SettingsScreen()),
            icon: Icon(Icons.settings_rounded, color: q.accent, size: 27),
          ),
          const Spacer(),
          Column(
            children: [
              Text(
                'قرآني',
                style: TextStyle(
                  color: q.textStrong,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'رفيق التلاوة والتدبّر',
                style: TextStyle(color: q.textMuted, fontSize: 11),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            tooltip: 'البحث القرآني',
            onPressed: _openSearch,
            icon: Icon(Icons.search_rounded, color: q.accent, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _hero(QuraniColors q) {
    return Container(
      height: 142,
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF12634A), Color(0xFF062F28)],
        ),
        border: Border.all(color: const Color(0xFFD5AD55), width: 1.2),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 18,
            top: 15,
            child: Icon(Icons.nightlight_round,
                color: const Color(0xFFE8C66F).withValues(alpha: .9), size: 25),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.menu_book_rounded,
                    color: Color(0xFFFFD77A), size: 66),
                const SizedBox(height: 4),
                Text(
                  'وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'ابدأ رحلتك مع كتاب الله',
                  style: TextStyle(color: q.textMuted.withValues(alpha: .95), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      color: const Color(0xFF064536),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFD5AD55), width: 1.2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFFFFD477), size: 35),
              const SizedBox(height: 9),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
