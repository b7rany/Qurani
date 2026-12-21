import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'hadith_library_screen.dart';

class HadithSectionScreen extends StatelessWidget {
  const HadithSectionScreen({super.key});

  void _open(BuildContext context, String collection) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => HadithLibraryScreen(collection: collection),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('الأحاديث النبوية'), centerTitle: true),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [q.heroGreen, q.accent.withValues(alpha: .82)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.menu_book_rounded, color: Color(0xFFE8D9B8), size: 38),
                  SizedBox(height: 12),
                  Text('السنة النبوية', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
                  SizedBox(height: 6),
                  Text('اجمع الصحيحين في مكتبة واحدة، وابحث في الأحاديث وتصفحها بعد تنزيلها للعمل دون إنترنت.',
                    style: TextStyle(color: Color(0xFFF3EBDD), height: 1.7)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _HadithCollectionCard(
              title: 'صحيح البخاري',
              author: 'الإمام محمد بن إسماعيل البخاري',
              description: 'تصفح الأحاديث وابحث في النصوص والأبواب.',
              icon: Icons.auto_stories_rounded,
              onTap: () => _open(context, 'صحيح البخاري'),
            ),
            const SizedBox(height: 14),
            _HadithCollectionCard(
              title: 'صحيح مسلم',
              author: 'الإمام مسلم بن الحجاج',
              description: 'مكتبة مستقلة ضمن قسم الأحاديث النبوية.',
              icon: Icons.menu_book_rounded,
              onTap: () => _open(context, 'صحيح مسلم'),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: q.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: q.border),
              ),
              child: Row(children: [
                Icon(Icons.offline_pin_rounded, color: q.accent),
                const SizedBox(width: 10),
                Expanded(child: Text('بعد تنزيل الصحيحين من المكتبة، تبقى النصوص محفوظة على الهاتف وتعمل دون اتصال.',
                  style: TextStyle(color: q.textMuted, height: 1.6, fontSize: 12))),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _HadithCollectionCard extends StatelessWidget {
  const _HadithCollectionCard({
    required this.title,
    required this.author,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title, author, description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Card(
      elevation: 0,
      color: q.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: q.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Container(
              width: 58, height: 58,
              decoration: BoxDecoration(color: q.tintA, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: q.accent, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: q.textStrong, fontSize: 17, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(author, style: TextStyle(color: q.textMuted, fontSize: 11)),
                const SizedBox(height: 6),
                Text(description, style: TextStyle(color: q.textMuted, fontSize: 12)),
              ],
            )),
            Icon(Icons.chevron_left_rounded, color: q.textMuted),
          ]),
        ),
      ),
    );
  }
}
