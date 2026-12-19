import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/quran_drawer.dart';
import '../bookmarks/bookmarks_screen.dart';
import '../progress/progress_screen.dart';
import '../search/quran_search_screen.dart';
import '../content/content_library_screen.dart';
import '../hadith/hadith_library_screen.dart';
import '../mushaf/mushaf_screen.dart';
import '../memorization/memorized_screen.dart';
import '../reader/reader_screen.dart';
import '../reciters/reciters_screen.dart';
import '../settings/settings_screen.dart';
import '../tafsir/tafsir_screen.dart';
import '../tajweed/tajweed_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  static const _items = <_NavItem>[
    _NavItem('الرئيسية', Icons.home_rounded),
    _NavItem('القرآن', Icons.menu_book_rounded),
    _NavItem('التقدم', Icons.insights_rounded),
    _NavItem('المحفوظات', Icons.bookmark_rounded),
    _NavItem('الإعدادات', Icons.settings_rounded),
  ];

  void _openMenu() => _scaffoldKey.currentState?.openDrawer();

  void _goTo(int index) => setState(() => _selectedIndex = index);

  void _openReader() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ReaderScreen()));
  }

  void _openTafsir() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TafsirScreen()));
  }

  void _openHadith(String collection) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => HadithLibraryScreen(collection: collection),
    ));
  }

  void _onDrawerSelected(DrawerDestination destination) {
    switch (destination) {
      case DrawerDestination.mushaf:
        _goTo(1);
      case DrawerDestination.bukhari:
        _openHadith('صحيح البخاري');
      case DrawerDestination.muslim:
        _openHadith('صحيح مسلم');
      case DrawerDestination.content:
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ContentLibraryScreen()));
      case DrawerDestination.settings:
        _goTo(4);
      case DrawerDestination.sources:
        showSourcesDialog(context);
      case DrawerDestination.tafsir:
        _openTafsir();
        break;
      case DrawerDestination.tajweed:
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TajweedScreen()));
        break;
      case DrawerDestination.reciters:
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RecitersScreen()));
        break;
      case DrawerDestination.memorize:
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => MemorizedScreen(onOpenReader: _openReader),
        ));
        break;
      case DrawerDestination.search:
        _openSearch();
        break;
    }
  }

  void _openSearch() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => QuranSearchScreen(onOpenReader: _openReader),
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
        body: SafeArea(child: _page),
        bottomNavigationBar: _ArabicNavigation(
          items: _items,
          selectedIndex: _selectedIndex,
          onSelected: _goTo,
        ),
      ),
    );
  }

  Widget get _page {
    switch (_selectedIndex) {
      case 1:
        return MushafScreen(onOpenMenu: _openMenu, onOpenSettings: () => _goTo(4));
      case 2:
        return ProgressScreen(onOpenReader: _openReader);
      case 3:
        return BookmarksScreen(onOpenReader: _openReader);
      case 4:
        return const SettingsScreen();
      default:
        return _homePage;
    }
  }

  Widget get _homePage {
    final q = context.q;
    final colors = Theme.of(context).colorScheme;
    final reading = ReadingScope.of(context);
    final last = reading.lastPosition;
    final bookmarkCount = reading.bookmarks.length;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 18, 20, 8),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A4735),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFD9B66C), width: 1.5),
                  ),
                  child: const Icon(Icons.menu_book_rounded, color: Color(0xFFE8D9B8), size: 29),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'القائمة',
                  onPressed: _openMenu,
                  icon: Icon(Icons.menu_rounded, color: q.textStrong, size: 28),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('السلام عليكم', style: TextStyle(color: q.textMuted, fontSize: 14)),
                      const SizedBox(height: 5),
                      Text('قرآني', style: TextStyle(color: q.textStrong, fontSize: 30, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: q.surfaceAlt,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: q.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ورد اليوم', style: TextStyle(color: q.accent, fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                Text('لم تبدأ وردك بعد', style: TextStyle(color: q.textStrong, fontSize: 25, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('ابدأ القراءة وسيُسجَّل تقدمك هنا.', style: TextStyle(color: q.textMuted, height: 1.5)),
                const SizedBox(height: 17),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _goTo(1),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('ابدأ الورد', style: TextStyle(fontWeight: FontWeight.w800)),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
            child: Text(
              'متابعة سريعة',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: q.textStrong),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            delegate: SliverChildListDelegate([
              _QuickCard(
                icon: Icons.menu_book_rounded,
                title: 'آخر موضع',
                value: last == null ? 'لا يوجد بعد' : 'السورة ${toArabicDigits(last.sura)}',
                detail: last == null ? 'يُحفظ بعد أول قراءة' : 'الآية ${toArabicDigits(last.aya)}',
                color: q.tintA,
                onTap: last == null ? () => _goTo(1) : _openReader,
              ),
              _QuickCard(icon: Icons.auto_awesome_rounded, title: 'الختمة الحالية', value: 'لم تبدأ', detail: 'تابع تقدمك هنا', color: q.tintB, onTap: () => _goTo(2)),
              _QuickCard(
                icon: Icons.bookmark_rounded,
                title: 'العلامات المرجعية',
                value: bookmarkCount == 0 ? 'لا يوجد' : '${toArabicDigits(bookmarkCount)} علامة',
                detail: 'اضغط مطولاً على الآية',
                color: q.tintC,
                onTap: () => _goTo(3),
              ),
            ]),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.32),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
            child: Card(
              elevation: 0,
              color: q.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: q.border)),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _openTafsir,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Container(width: 48, height: 48,
                      decoration: BoxDecoration(color: q.tintA, borderRadius: BorderRadius.circular(15)),
                      child: Icon(Icons.auto_stories_rounded, color: q.accent, size: 25)),
                    const SizedBox(width: 13),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('التفسير الميسر', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w900, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text('افهم معاني الآيات من مصدر موثوق', style: TextStyle(color: q.textMuted, fontSize: 11)),
                    ])),
                    Icon(Icons.chevron_left_rounded, color: q.textMuted),
                  ]),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Row(
              children: [
                Text('كتب الحديث', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: q.textStrong)),
                const Spacer(),
                Text('كتابان مستقلان', style: TextStyle(color: q.gold, fontSize: 11, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            delegate: SliverChildListDelegate([
              _HadithBookCard(
                title: 'صحيح البخاري',
                author: 'الإمام البخاري',
                icon: Icons.menu_book_rounded,
                accent: const Color(0xFFB78A43),
                onTap: () => _openHadith('صحيح البخاري'),
              ),
              _HadithBookCard(
                title: 'صحيح مسلم',
                author: 'الإمام مسلم',
                icon: Icons.auto_stories_rounded,
                accent: const Color(0xFF557D68),
                onTap: () => _openHadith('صحيح مسلم'),
              ),
            ]),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.12,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: TextField(
              readOnly: true,
              onTap: _openSearch,
              decoration: InputDecoration(
                hintText: 'ابحث في القرآن',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: q.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
            child: Card(
              elevation: 0,
              color: q.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(radius: 25, backgroundColor: q.tintA, child: Icon(Icons.spa_outlined, color: q.textStrong)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('اقرأ بترتيل', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 5),
                          Text('اجعل وردك اليومي مساحة للتدبر والسكينة', style: TextStyle(color: q.textMuted, height: 1.4, fontSize: 12)),
                        ],
                      ),
                    ),
                    TextButton(onPressed: () => _goTo(1), child: const Text('ابدأ الآن')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ArabicNavigation extends StatelessWidget {
  const _ArabicNavigation({required this.items, required this.selectedIndex, required this.onSelected});

  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.q.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _NavButton(item: items[i], selected: i == selectedIndex, onTap: () => onSelected(i))),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final color = selected ? q.accent : q.textMuted;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(item.label, style: TextStyle(color: color, fontSize: 11, fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 3,
              width: selected ? 28 : 0,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.detail,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final String detail;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Card(
      elevation: 0,
      color: color,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: q.surface,
                child: Icon(icon, color: q.textStrong, size: 25),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: q.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: q.textMuted, fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HadithBookCard extends StatelessWidget {
  const _HadithBookCard({
    required this.title,
    required this.author,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String author;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Card(
      elevation: 0,
      color: q.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: q.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 58,
                height: 68,
                decoration: BoxDecoration(
                  color: q.heroGreen,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent, width: 2),
                ),
                child: Icon(icon, color: const Color(0xFFF0D69A), size: 31),
              ),
              const SizedBox(height: 10),
              Text(title, textAlign: TextAlign.center, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 4),
              Text(author, textAlign: TextAlign.center, style: TextStyle(color: q.textMuted, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon);

  final String label;
  final IconData icon;
}
