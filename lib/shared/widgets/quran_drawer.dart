import 'package:material_ui/material_ui.dart';

enum DrawerDestination {
  mushaf('المصحف الشريف', Icons.menu_book_rounded),
  tafsir('التفسير وأسباب النزول', Icons.auto_stories_rounded),
  tajweed('أحكام التجويد', Icons.palette_rounded),
  reciters('الاستماع للقراء', Icons.headphones_rounded),
  memorize('الحفظ والختمات', Icons.flag_rounded),
  bukhari('صحيح البخاري', Icons.verified_rounded),
  muslim('صحيح مسلم', Icons.library_books_rounded),
  search('البحث والمفضلة', Icons.search_rounded),
  settings('الإعدادات', Icons.settings_rounded),
  sources('المصادر والتراخيص', Icons.fact_check_rounded);

  const DrawerDestination(this.title, this.icon);
  final String title;
  final IconData icon;
}

/// القائمة الجانبية العامة للتطبيق. تُغلق نفسها ثم تستدعي [onSelected].
class QuraniDrawer extends StatelessWidget {
  const QuraniDrawer({super.key, required this.onSelected});

  final ValueChanged<DrawerDestination> onSelected;

  static const _green = Color(0xFF064B35);
  static const _gold = Color(0xFFE8B943);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: _green,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'قرآني',
              textAlign: TextAlign.center,
              style: TextStyle(color: _gold, fontSize: 30, fontWeight: FontWeight.w900),
            ),
            const Divider(color: _gold),
            for (final item in DrawerDestination.values)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B6044),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _gold.withValues(alpha: .55)),
                  ),
                  child: Icon(item.icon, color: _gold, size: 23),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onSelected(item);
                },
              ),
          ],
        ),
      ),
    );
  }
}
