import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

enum DrawerDestination {
  mushaf('المصحف الشريف', Icons.menu_book_rounded),
  reciters('الاستماع للقراء', Icons.headphones_rounded),
  tafsir('التفسير وأسباب النزول', Icons.auto_stories_rounded),
  search('البحث والفهارس', Icons.search_rounded),
  memorize('الحفظ والمحفوظات', Icons.bookmark_added_rounded),
  sciences('علوم القرآن', Icons.school_rounded),
  content('المصاحف والتنزيلات', Icons.cloud_download_rounded),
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
    const sections = <_DrawerSection>[
      _DrawerSection('القراءة والاستماع', [DrawerDestination.mushaf, DrawerDestination.reciters]),
      _DrawerSection('التدبر والمعرفة', [DrawerDestination.tafsir, DrawerDestination.sciences, DrawerDestination.search]),
      _DrawerSection('الحفظ والمكتبة', [DrawerDestination.memorize, DrawerDestination.content]),
      _DrawerSection('التطبيق', [DrawerDestination.settings, DrawerDestination.sources]),
    ];

    return Drawer(
      backgroundColor: q.background,
      child: SafeArea(
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
                colors: [Color(0xFF155B43), Color(0xFF0A382C)]),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(26), bottomRight: Radius.circular(26)),
            ),
            child: Column(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset('assets/images/qurani_icon.jpg', width: 76, height: 76, fit: BoxFit.cover),
              ),
              const SizedBox(height: 10),
              const Text('قرآني', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              const Text('رفيق التلاوة والتدبّر', style: TextStyle(color: Color(0xFFE8D9B8), fontSize: 12)),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              children: [
                for (final section in sections) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 7),
                    child: Text(section.title, style: TextStyle(color: q.accent, fontWeight: FontWeight.w900, fontSize: 12)),
                  ),
                  for (final item in section.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: q.surface,
                        borderRadius: BorderRadius.circular(15),
                        child: ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 1),
                          leading: Container(
                            width: 38, height: 38,
                            decoration: BoxDecoration(color: q.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                            child: Icon(item.icon, color: q.accent, size: 21),
                          ),
                          title: Text(item.title, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700, fontSize: 14)),
                          trailing: Icon(Icons.chevron_left_rounded, color: q.textMuted, size: 20),
                          onTap: () { Navigator.pop(context); onSelected(item); },
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _DrawerSection {
  const _DrawerSection(this.title, this.items);
  final String title;
  final List<DrawerDestination> items;
}
