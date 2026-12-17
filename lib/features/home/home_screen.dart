import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _sections = <_Section>[
    _Section('المصحف الشريف', 'القراءة بالصفحات أو عرض الآيات', Icons.menu_book_rounded),
    _Section('التفسير وأسباب النزول', 'فهم الآيات مع توثيق المصادر', Icons.auto_stories_rounded),
    _Section('أحكام التجويد', 'ألوان إرشادية لأحكام التلاوة', Icons.palette_outlined),
    _Section('الاستماع للقراء', 'التلاوات وإدارة التنزيلات', Icons.headphones_rounded),
    _Section('الحفظ والختمات', 'خطط الحفظ والمراجعة والإنجاز', Icons.bookmark_added_outlined),
    _Section('صحيح البخاري', 'الأحاديث والأبواب والبحث', Icons.menu_book_outlined),
    _Section('صحيح مسلم', 'الأحاديث والأبواب والبحث', Icons.library_books_outlined),
    _Section('البحث والمفضلة', 'العثور على الآيات والأحاديث المحفوظة', Icons.search_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('قرآني', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'الإعدادات',
              onPressed: () {},
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.primaryContainer],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      style: TextStyle(color: colors.onPrimary, fontSize: 21, height: 1.8),
                    ),
                    const SizedBox(height: 8),
                    Text('رفيقك للقراءة والتدبر',
                      style: TextStyle(color: colors.onPrimary.withValues(alpha: .9)),
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.onPrimary,
                        side: BorderSide(color: colors.onPrimary.withValues(alpha: .65)),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('متابعة آخر قراءة'),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: Text('أقسام قرآني', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = _sections[index];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('قسم ${item.title} قيد التجهيز')),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(item.icon, size: 30, color: colors.primary),
                              const SizedBox(height: 12),
                              Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 5),
                              Text(item.subtitle, style: Theme.of(context).textTheme.bodySmall),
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
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Text(
                  'تنبيه: نصوص المصحف والأحاديث والتفاسير ستُربط بمصادر موثوقة ومراجعة قبل إتاحتها.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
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
