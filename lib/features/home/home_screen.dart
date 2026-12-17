// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../mushaf/mushaf_screen.dart';
import '../hadith/hadith_library_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _sections = <_Section>[
    _Section('المصحف الشريف', 'قراءة الصفحات والتنقل بين الطبعات', Icons.menu_book_rounded),
    _Section('التفسير وأسباب النزول', 'تدبر الآيات ومراجعة المصادر', Icons.auto_stories_rounded),
    _Section('أحكام التجويد', 'ألوان توضيحية لأحكام التلاوة', Icons.palette_outlined),
    _Section('الاستماع للقراء', 'تلاوات ومتابعة الآيات صوتياً', Icons.headphones_rounded),
    _Section('الحفظ والختمات', 'خطط الحفظ والمراجعة والورد', Icons.bookmark_added_outlined),
    _Section('صحيح البخاري', 'الأبواب والأحاديث والبحث', Icons.menu_book_outlined),
    _Section('صحيح مسلم', 'الأبواب والأحاديث والبحث', Icons.library_books_outlined),
    _Section('البحث والمفضلة', 'آيات وأحاديث وعلامات محفوظة', Icons.search_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('قرآني', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: .2)),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'الإعدادات',
              onPressed: () => _showSettings(context),
              icon: const Icon(Icons.tune_rounded),
            ),
          ],
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF124B3D),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF124B3D).withValues(alpha: .18), blurRadius: 22, offset: const Offset(0, 10)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(16)),
                          child: const Icon(Icons.auto_stories_rounded, color: Color(0xFFE7C98A), size: 28),
                        ),
                        const Spacer(),
                        const Text('قُرْآنِي', style: TextStyle(color: Color(0xFFE7C98A), fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا',
                      style: TextStyle(color: Colors.white, fontSize: 25, height: 1.8, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text('مساحتك للقراءة والتدبر والاستماع', style: TextStyle(color: Colors.white.withValues(alpha: .82), fontSize: 13)),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MushafScreen())),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFE7C98A),
                          foregroundColor: const Color(0xFF173E34),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: const Text('ابدأ القراءة', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text('أقسام التطبيق', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    Text('الإصدار الأول', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.primary)),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = _sections[index];
                    return Card(
                      elevation: 0,
                      color: colors.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: colors.outlineVariant.withValues(alpha: .55)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          if (index == 0) {
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MushafScreen()));
                          } else if (index == 5 || index == 6) {
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => HadithLibraryScreen(collection: item.title)));
                          } else {
                            _showComingSoon(context, item.title);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(14)),
                                child: Icon(item.icon, size: 25, color: colors.onPrimaryContainer),
                              ),
                              const SizedBox(height: 12),
                              Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                              const SizedBox(height: 5),
                              Text(item.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: _sections.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.08,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
                child: Column(
                  children: [
                    Divider(color: colors.outlineVariant),
                    const SizedBox(height: 8),
                    Text('إعداد وتصميم: طارق البحراني',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: colors.primary)),
                    const SizedBox(height: 4),
                    Text('نسأل الله أن يجعله عملاً نافعاً',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('قسم $section قيد التطوير')),
    );
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('إعدادات قرآني', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 12),
              ListTile(leading: Icon(Icons.brightness_6_outlined), title: Text('الوضع الليلي والنهاري'), subtitle: Text('سيتم تفعيل التحكم الكامل في إعدادات العرض لاحقاً')),
              ListTile(leading: Icon(Icons.text_fields_rounded), title: Text('حجم الخط'), subtitle: Text('سيظهر التحكم داخل قارئ المصحف')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section {
  const _Section(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}
