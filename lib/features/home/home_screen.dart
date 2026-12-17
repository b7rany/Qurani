import 'package:material_ui/material_ui.dart';

import '../mushaf/mushaf_screen.dart';
import '../hadith/hadith_library_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const _items = <_NavItem>[
    _NavItem('الرئيسية', Icons.home_rounded),
    _NavItem('القرآن', Icons.menu_book_rounded),
    _NavItem('التقدم', Icons.insights_rounded),
    _NavItem('المحفوظات', Icons.bookmark_rounded),
    _NavItem('الإعدادات', Icons.settings_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F7F3),
        body: SafeArea(child: _page),
        bottomNavigationBar: _ArabicNavigation(
          items: _items,
          selectedIndex: _selectedIndex,
          onSelected: (index) => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }

  Widget get _page {
    switch (_selectedIndex) {
      case 1:
        return const MushafScreen();
      case 2:
        return const _SimplePage(title: 'التقدم', icon: Icons.insights_rounded, message: 'ستظهر هنا الختمات وخطط الحفظ والمراجعة.');
      case 3:
        return const _SimplePage(title: 'المحفوظات', icon: Icons.bookmark_rounded, message: 'ستجد هنا العلامات والملاحظات والتلاوات المحفوظة.');
      case 4:
        return const _SimplePage(title: 'الإعدادات', icon: Icons.settings_rounded, message: 'إعدادات المظهر والخط والتنزيل والعمل دون اتصال.');
      default:
        return _homePage;
    }
  }

  Widget get _homePage {
    final colors = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('السلام عليكم', style: TextStyle(color: Color(0xFF6F766F), fontSize: 14)),
                      SizedBox(height: 5),
                      Text('قرآني', style: TextStyle(color: Color(0xFF123D30), fontSize: 30, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () {},
                    customBorder: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.notifications_none_rounded, color: Color(0xFF183E32)),
                    ),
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
            decoration: BoxDecoration(color: const Color(0xFFE4ECE3), borderRadius: BorderRadius.circular(28), border: Border.all(color: const Color(0xFFD6E1D4))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ورد اليوم', style: TextStyle(color: Color(0xFFB35F32), fontWeight: FontWeight.w800)),
              const SizedBox(height: 9),
              const Text('١٢ من ٢٠ دقيقة', style: TextStyle(color: Color(0xFF173C30), fontSize: 25, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              ClipRRect(borderRadius: BorderRadius.circular(20), child: const LinearProgressIndicator(value: .6, minHeight: 9, backgroundColor: Color(0xFFC7D2C3), color: Color(0xFF789B79))),
              const SizedBox(height: 17),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => setState(() => _selectedIndex = 1),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('ابدأ الورد', style: TextStyle(fontWeight: FontWeight.w800)),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 22, 20, 12), child: Row(children: [Text('متابعة سريعة', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF183E32))), const Spacer(), Text('اليوم', style: TextStyle(color: colors.primary, fontWeight: FontWeight.w700))]))),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            delegate: SliverChildListDelegate([
              _QuickCard(icon: Icons.menu_book_rounded, title: 'آخر موضع', value: 'سورة الفاتحة', detail: 'الآية ٥', color: const Color(0xFFEAF1E9), onTap: () => setState(() => _selectedIndex = 1)),
              _QuickCard(icon: Icons.auto_awesome_rounded, title: 'الختمة الحالية', value: 'الجزء الرابع', detail: '١٨١ من ٦٠٤ صفحة', color: const Color(0xFFF4EDE2), onTap: () => setState(() => _selectedIndex = 2)),
              _QuickCard(icon: Icons.headphones_rounded, title: 'التلاوات المحفوظة', value: '٣٥ تلاوة', detail: 'محفوظة في وردك', color: const Color(0xFFE8F0EF), onTap: () => setState(() => _selectedIndex = 3)),
            ]),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.32),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Row(
              children: [
                Text('كتب الحديث', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF183E32))),
                const Spacer(),
                const Text('كتابان مستقلان', style: TextStyle(color: Color(0xFF8A7654), fontSize: 11, fontWeight: FontWeight.w700)),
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
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const HadithLibraryScreen(collection: 'صحيح البخاري'),
                )),
              ),
              _HadithBookCard(
                title: 'صحيح مسلم',
                author: 'الإمام مسلم',
                icon: Icons.auto_stories_rounded,
                accent: const Color(0xFF557D68),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const HadithLibraryScreen(collection: 'صحيح مسلم'),
                )),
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
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 12), child: TextField(decoration: InputDecoration(hintText: 'ابحث في القرآن', prefixIcon: const Icon(Icons.search_rounded), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18))))),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
            child: Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const CircleAvatar(radius: 25, backgroundColor: Color(0xFFEAF1E9), child: Icon(Icons.spa_outlined, color: Color(0xFF315D46))),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('اقرأ بترتيل', style: TextStyle(color: Color(0xFF183E32), fontWeight: FontWeight.w800, fontSize: 16)),
                          SizedBox(height: 5),
                          Text('اجعل وردك اليومي مساحة للتدبر والسكينة', style: TextStyle(color: Color(0xFF737B74), height: 1.4, fontSize: 12)),
                        ],
                      ),
                    ),
                    TextButton(onPressed: () => setState(() => _selectedIndex = 1), child: const Text('ابدأ الآن')),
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
  Widget build(BuildContext context) => Material(color: Colors.white, child: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(8, 8, 8, 6), child: Row(textDirection: TextDirection.rtl, children: [for (var i = 0; i < items.length; i++) Expanded(child: _NavButton(item: items[i], selected: i == selectedIndex, onTap: () => onSelected(i)))]))));
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFFB65F32) : const Color(0xFF66706A);
    return InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(item.icon, color: color, size: 24), const SizedBox(height: 3), Text(item.label, style: TextStyle(color: color, fontSize: 11, fontWeight: selected ? FontWeight.w800 : FontWeight.w600)), const SizedBox(height: 3), AnimatedContainer(duration: const Duration(milliseconds: 180), height: 3, width: selected ? 28 : 0, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)))])));
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.icon, required this.title, required this.value, required this.detail, required this.color, required this.onTap});
  final IconData icon;
  final String title;
  final String value;
  final String detail;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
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
              backgroundColor: Colors.white,
              child: Icon(icon, color: const Color(0xFF244D3D), size: 25),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF687169), fontSize: 11, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(value, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF183E32), fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF7A817B), fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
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
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: const BorderSide(color: Color(0xFFE8E4DA)),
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
                color: const Color(0xFF164B3D),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accent, width: 2),
              ),
              child: Icon(icon, color: const Color(0xFFF0D69A), size: 31),
            ),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF183E32), fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 4),
            Text(author, textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF777D75), fontSize: 11)),
          ],
        ),
      ),
    ),
  );
}

class _NavItem {
  const _NavItem(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _SimplePage extends StatelessWidget {
  const _SimplePage({required this.title, required this.icon, required this.message});
  final String title;
  final IconData icon;
  final String message;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 58, color: const Color(0xFF789B79)), const SizedBox(height: 18), Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Color(0xFF183E32))), const SizedBox(height: 10), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF6F766F), height: 1.7))])));
}
