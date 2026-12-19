import 'package:material_ui/material_ui.dart';

class TajweedScreen extends StatelessWidget {
  const TajweedScreen({super.key});

  static const _sections = <(String, String, String)>[
    ('أحكام النون الساكنة والتنوين', 'الإظهار، الإدغام، الإقلاب، الإخفاء', 'تُعرف أحكامها من الحرف الذي يأتي بعد النون الساكنة أو التنوين.'),
    ('أحكام الميم الساكنة', 'الإظهار الشفوي، الإدغام الشفوي، الإخفاء الشفوي', 'تُراعى صفة الميم عند التقائها بالحرف التالي.'),
    ('المدود', 'المد الطبيعي والفرعي', 'تختلف مقادير المد بحسب نوعه وسببه والرواية المتّبعة.'),
    ('القلقلة', 'قطب جد', 'تظهر صفة القلقلة عند سكون أحد حروفها، ولها مراتب بحسب الموضع.'),
    ('التفخيم والترقيق', 'صفات الحروف', 'تُراعى أحكام التفخيم والترقيق، ومنها أحكام الراء ولام لفظ الجلالة.'),
    ('مخارج الحروف وصفاتها', 'المخرج والصفة', 'إتقان المخارج والصفات أساس سلامة النطق والتلاوة.'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('أحكام التجويد')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('دليل مختصر للتجويد', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('تعرف على أبواب التجويد الأساسية. هذه مقدمة تعليمية، ولا تغني عن التلقي والمشافهة على يد معلّم متقن.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final section in _sections)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.menu_book_rounded),
                  title: Text(section.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('${section.$2}\n${section.$3}'),
                  ),
                  isThreeLine: true,
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'تنبيه: تفاصيل الأداء ومقادير المد وبعض الأوجه تختلف باختلاف الرواية والطريق. اعتمد مصحفًا ومرجعًا خاصًا بالرواية التي تقرأ بها.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
