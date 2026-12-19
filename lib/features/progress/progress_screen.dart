import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/theme/app_colors.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, this.onOpenReader});

  final VoidCallback? onOpenReader;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final reading = ReadingScope.of(context);
    final last = reading.lastPosition;
    final page = last?.page;
    final fraction = page == null ? 0.0 : (page.clamp(1, 604) / 604);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('التقدم', style: TextStyle(color: q.textStrong, fontSize: 27, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text('ملخص موضع قراءتك والعلامات المحفوظة على هذا الجهاز.', style: TextStyle(color: q.textMuted, height: 1.6)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.list(
              children: [
                Card(
                  color: q.surface,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: q.border)),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.menu_book_rounded, color: q.accent),
                          const SizedBox(width: 9),
                          Text('موضع القراءة المحفوظ', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
                        ]),
                        const SizedBox(height: 18),
                        if (last == null) ...[
                          Text('لم يُحفظ موضع قراءة بعد', style: TextStyle(color: q.textStrong, fontSize: 18, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 7),
                          Text('ابدأ من المصحف، وسيُحفظ آخر موضع تصل إليه تلقائياً.', style: TextStyle(color: q.textMuted, height: 1.6)),
                        ] else ...[
                          Text('السورة ${toArabicDigits(last.sura)} — الآية ${toArabicDigits(last.aya)}', style: TextStyle(color: q.textStrong, fontSize: 19, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 8),
                          Text(page == null ? 'موضع محفوظ دون رقم صفحة' : 'الصفحة ${toArabicDigits(page)} من ٦٠٤', style: TextStyle(color: q.textMuted)),
                          if (page != null) ...[
                            const SizedBox(height: 15),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: fraction,
                                minHeight: 9,
                                backgroundColor: q.surfaceAlt,
                                color: q.accent,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text('موضعك في المصحف: ${toArabicDigits((fraction * 100).round())}٪', style: TextStyle(color: q.textMuted, fontSize: 12)),
                            ),
                          ],
                        ],
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: onOpenReader,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('متابعة القراءة'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  color: q.surface,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: q.border)),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: q.tintA, child: Icon(Icons.bookmark_rounded, color: q.accent)),
                    title: Text('العلامات المرجعية', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
                    subtitle: Text('الآيات التي حفظتها للرجوع إليها', style: TextStyle(color: q.textMuted)),
                    trailing: Text(toArabicDigits(reading.bookmarks.length), style: TextStyle(color: q.accent, fontSize: 21, fontWeight: FontWeight.w900)),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  color: q.surface,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: q.border)),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: q.tintB, child: Icon(Icons.school_rounded, color: q.accent)),
                    title: Text('آيات الحفظ', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
                    subtitle: Text('الآيات التي سجلتها للحفظ من شاشة القراءة (اضغط رقم الآية مرتين)', style: TextStyle(color: q.textMuted)),
                    trailing: Text(toArabicDigits(reading.memorized.length), style: TextStyle(color: q.accent, fontSize: 21, fontWeight: FontWeight.w900)),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: q.surfaceAlt, borderRadius: BorderRadius.circular(18), border: Border.all(color: q.border)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.info_outline_rounded, color: q.accent),
                    const SizedBox(width: 10),
                    Expanded(child: Text('هذا الملخص يعرض البيانات المحفوظة فعلياً. إحصاءات الأيام والختمات وخطط المراجعة ستظهر عند إضافة نظام تتبع مستقل لها؛ ولا تُحتسب قراءة غير مسجلة.', style: TextStyle(color: q.textMuted, height: 1.6, fontSize: 12))),
                  ]),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
