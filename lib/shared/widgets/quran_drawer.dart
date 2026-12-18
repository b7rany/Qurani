import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

enum DrawerDestination {
  mushaf('المصحف الشريف', Icons.menu_book_rounded),
  tafsir('التفاسير وأسباب النزول', Icons.auto_stories_rounded),
  content('تنزيل المكتبة دون إنترنت', Icons.cloud_download_rounded),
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

class QuraniDrawer extends StatelessWidget {
  const QuraniDrawer({super.key, required this.onSelected});
  final ValueChanged<DrawerDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Drawer(
      backgroundColor: q.background,
      child: SafeArea(child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
              colors: [Color(0xFF155B43), Color(0xFF0A382C)]),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
          ),
          child: Column(children: [
            Container(
              width: 68, height: 68,
              decoration: BoxDecoration(
                color: const Color(0xFF0A4735),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD9B66C), width: 2),
              ),
              child: const Icon(Icons.menu_book_rounded, color: Color(0xFFE8D9B8), size: 42),
            ),
            SizedBox(height: 8),
            Text('قرآني', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)),
            SizedBox(height: 3),
            Text('رفيق التلاوة والتدبّر', style: TextStyle(color: Color(0xFFE8D9B8), fontSize: 12)),
          ]),
        ),
        Expanded(child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          children: [
            for (final item in DrawerDestination.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Material(
                  color: isDark ? const Color(0xFFEAF1EC) : q.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 1),
                    leading: Container(width: 38, height: 38,
                      decoration: BoxDecoration(color: isDark ? const Color(0xFFDCE7DF) : q.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                      child: Icon(item.icon, color: isDark ? const Color(0xFF174B36) : q.accent, size: 21)),
                    title: Text(item.title, style: TextStyle(color: isDark ? const Color(0xFF173F2F) : q.textStrong, fontWeight: FontWeight.w700, fontSize: 14)),
                    trailing: Icon(Icons.chevron_left_rounded, color: isDark ? const Color(0xFF456354) : q.textMuted, size: 20),
                    onTap: () { Navigator.pop(context); onSelected(item); },
                  ),
                ),
              ),
          ],
        )),
      ])),
    );
  }
}
