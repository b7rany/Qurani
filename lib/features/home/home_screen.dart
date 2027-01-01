import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/quran/quran_metadata.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/quran_drawer.dart';
import '../bookmarks/bookmarks_screen.dart';
import '../progress/progress_screen.dart';
import '../search/quran_search_screen.dart';
import '../content/content_library_screen.dart';
import '../mushaf/mushaf_screen.dart';
import '../mushaf/quran_index_screen.dart';
import '../memorization/memorized_screen.dart';
import '../reader/reader_screen.dart';
import '../reciters/reciters_screen.dart';
import '../settings/settings_screen.dart';
import '../tafsir/tafsir_screen.dart';
import '../sciences/quran_sciences_screen.dart';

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


  void _onDrawerSelected(DrawerDestination destination) {
    switch (destination) {
      case DrawerDestination.mushaf:
        _goTo(1);
      case DrawerDestination.content:
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ContentLibraryScreen()));
      case DrawerDestination.settings:
        _goTo(4);
      case DrawerDestination.sources:
        showSourcesDialog(context);
      case DrawerDestination.tafsir:
        _openTafsir();
        break;
      case DrawerDestination.sciences:
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuranSciencesScreen()));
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
    final reading = ReadingScope.of(context);
    final last = reading.lastPosition;
    final lastText = last == null
        ? 'ابدأ القراءة الآن'
        : 'سورة ${surahMetaByNumber(last.sura).name} - الآية ${toArabicDigits(last.aya)}';

    final tiles = <_HomeTileData>[
      _HomeTileData(
        title: 'القرآن الكريم',
        subtitle: 'قراءة',
        icon: Icons.menu_book_rounded,
        highlighted: true,
        onTap: _openReader,
      ),
      _HomeTileData(
        title: 'القرآن الكريم',
        subtitle: 'استماع',
        icon: Icons.headphones_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RecitersScreen()),
        ),
      ),
      _HomeTileData(
        title: 'التفسير',
        icon: Icons.auto_stories_rounded,
        onTap: _openTafsir,
      ),
      _HomeTileData(
        title: 'أسباب النزول',
        icon: Icons.history_edu_rounded,
        onTap: _openTafsir,
      ),
      _HomeTileData(
        title: 'علوم القرآن',
        icon: Icons.mosque_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const QuranSciencesScreen()),
        ),
      ),
      _HomeTileData(
        title: 'المؤشرات والفهارس',
        icon: Icons.format_list_bulleted_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const QuranIndexScreen()),
        ),
      ),
      _HomeTileData(
        title: 'البحث القرآني',
        icon: Icons.search_rounded,
        onTap: _openSearch,
      ),
      _HomeTileData(
        title: 'الحفظ والمحفوظات',
        icon: Icons.bookmark_rounded,
        onTap: () => _goTo(3),
      ),
      _HomeTileData(
        title: 'الإعدادات',
        icon: Icons.settings_rounded,
        onTap: () => _goTo(4),
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF071A1D), Color(0xFF0B2326), Color(0xFF07181B)],
        ),
      ),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _IslamicArchPainter()),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'الإعدادات',
                                onPressed: () => _goTo(4),
                                icon: const Icon(Icons.settings_rounded, color: Color(0xFFE7C973)),
                              ),
                              IconButton(
                                tooltip: 'القائمة',
                                onPressed: _openMenu,
                                icon: const Icon(Icons.menu_rounded, color: Color(0xFFE7C973)),
                              ),
                            ],
                          ),
                          IconButton(
                            tooltip: 'البحث القرآني',
                            onPressed: _openSearch,
                            icon: const Icon(Icons.search_rounded, color: Color(0xFFE7C973)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 54),
                      const Text(
                        'قرآني',
                        style: TextStyle(
                          color: Color(0xFFE7C973),
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          shadows: [
                            Shadow(color: Color(0x99000000), blurRadius: 12, offset: Offset(0, 3)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 24,
                            child: Divider(color: Color(0xFFB58A43), thickness: 1.2),
                          ),
                          Flexible(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'القرآن الكريم وعلومه',
                                  style: TextStyle(
                                    color: Color(0xFFF3E7C9),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 24,
                            child: Divider(color: Color(0xFFB58A43), thickness: 1.2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: last == null ? () => _goTo(1) : _openReader,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [Color(0xFF0E7B52), Color(0xFF09573B)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFF34C48B), width: 1.2),
                      boxShadow: const [
                        BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0x28FFFFFF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.menu_book_rounded, color: Color(0xFFF8F1DC), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'آخر موضع قراءة',
                                style: TextStyle(
                                  color: Color(0xFFD5F3E4),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                lastText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 26),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.96,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _HomeGridTile(data: tiles[index]),
                childCount: tiles.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A2023),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFB58A43), width: 1.2),
                ),
                child: const Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFE7C973),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeTileData {
  const _HomeTileData({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;
}

class _HomeGridTile extends StatelessWidget {
  const _HomeGridTile({required this.data});

  final _HomeTileData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0D2428),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: data.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: data.highlighted ? const Color(0xFF21B573) : const Color(0xFF1A4346),
              width: data.highlighted ? 1.6 : 1.0,
            ),
            gradient: data.highlighted
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF103733), Color(0xFF0B2326)],
                  )
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 96,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    data.icon,
                    size: 28,
                    color: data.highlighted ? const Color(0xFFE7C973) : const Color(0xFFEADBC0),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    data.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFF3ECE0),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  if (data.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      data.subtitle!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF6AD5A4),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IslamicArchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final archPaint = Paint()
      ..color = const Color(0x44D9B66C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.3),
        radius: 0.85,
        colors: const [Color(0x3322A06B), Color(0x00071A1D)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), glowPaint);

    final w = size.width;
    final h = size.height;
    final archPath = Path()
      ..moveTo(w * 0.1, h)
      ..lineTo(w * 0.1, h * 0.42)
      ..quadraticBezierTo(w * 0.12, h * 0.12, w * 0.5, h * 0.04)
      ..quadraticBezierTo(w * 0.88, h * 0.12, w * 0.9, h * 0.42)
      ..lineTo(w * 0.9, h);
    canvas.drawPath(archPath, archPaint);

    // Subtle crescent at the top center
    final moonCenter = Offset(w * 0.5, h * 0.2);
    final moonPaint = Paint()..color = const Color(0xFFE7C973);
    canvas.saveLayer(Rect.fromCircle(center: moonCenter, radius: 22), Paint());
    canvas.drawCircle(moonCenter, 13, moonPaint);
    canvas.drawCircle(
      moonCenter.translate(-5, -3),
      11,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ArabicNavigation extends StatelessWidget {
  const _ArabicNavigation({required this.items, required this.selectedIndex, required this.onSelected});

  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final isHome = selectedIndex == 0;
    return Material(
      color: isHome ? const Color(0xFF07171A) : context.q.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    selected: i == selectedIndex,
                    darkSurface: isHome,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.darkSurface,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final bool darkSurface;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final color = darkSurface
        ? (selected ? const Color(0xFFE7C973) : const Color(0xFF93B3B0))
        : (selected ? q.accent : q.textMuted);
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
            Text(
              item.label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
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

class _NavItem {
  const _NavItem(this.label, this.icon);

  final String label;
  final IconData icon;
}
