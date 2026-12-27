import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _sections = <_HomeSection>[
    _HomeSection(Icons.menu_book_rounded, 'المصحف', 'قراءة القرآن والتنقل بين السور والآيات'),
    _HomeSection(Icons.auto_stories_rounded, 'التفسير', 'التفاسير والمقارنة وأسباب النزول'),
    _HomeSection(Icons.search_rounded, 'البحث', 'البحث في القرآن ومصادره'),
    _HomeSection(Icons.bookmark_outline_rounded, 'مكتبتي', 'المحفوظات والعلامات والمجموعات'),
    _HomeSection(Icons.headphones_rounded, 'التلاوات', 'القراء والتنزيل والتشغيل'),
    _HomeSection(Icons.insights_rounded, 'إحصائياتي', 'القراءة والحفظ والمراجعة'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('قرآني'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'رفيقك للقراءة والتدبر',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'محتوى قرآني وأدوات دراسة تعمل دون اتصال.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.bookmark_added_outlined),
                ),
                title: const Text('متابعة القراءة'),
                subtitle: const Text('سيظهر هنا آخر موضع قراءة بعد تفعيل المصحف.'),
                trailing: const Icon(Icons.chevron_left),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'الأقسام الرئيسية',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _sections.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
              ),
              itemBuilder: (context, index) {
                final section = _sections[index];
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('قسم «${section.title}» ضمن مراحل التطوير.')),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(section.icon, size: 28, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 10),
                          Text(section.title, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            section.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'تنبيه: هذه نسخة تأسيسية للواجهة والبنية، وستُفعّل الأقسام تباعاً بعد تجهيز المحتوى الموثق واختباره.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeSection {
  const _HomeSection(this.icon, this.title, this.description);

  final IconData icon;
  final String title;
  final String description;
}
