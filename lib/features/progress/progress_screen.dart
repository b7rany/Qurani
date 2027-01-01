import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/quran/quran_metadata.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/theme/app_colors.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, this.onOpenReader});

  final VoidCallback? onOpenReader;

  Future<void> _showAddNoteDialog(BuildContext context, ReadingController reading) async {
    final last = reading.lastPosition;
    final sura = last?.sura ?? 1;
    final aya = last?.aya ?? 1;
    final page = last?.page;
    final surahName = surahMetaByNumber(sura).name;

    final saved = await showDialog<String>(
      context: context,
      builder: (_) => _AddNoteDialog(surahName: surahName, aya: aya),
    );
    if (saved != null && saved.trim().isNotEmpty) {
      reading.addNote(sura: sura, aya: aya, page: page, text: saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final reading = ReadingScope.of(context);
    final last = reading.lastPosition;
    final page = last?.page;
    final fraction = page == null ? 0.0 : (page.clamp(1, 604) / 604);
    final remainingPages = (604 - (page ?? 0)).clamp(0, 604);
    final estimatedDays = (remainingPages / reading.dailyPagesGoal).ceil();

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
                  Text('ملخص موضع قراءتك والختمات والملاحظات المحفوظة على هذا الجهاز.', style: TextStyle(color: q.textMuted, height: 1.6)),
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
                          Expanded(
                            child: Text('موضع القراءة المحفوظ', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
                          ),
                        ]),
                        const SizedBox(height: 18),
                        if (last == null) ...[
                          Text('لم يُحفظ موضع قراءة بعد', style: TextStyle(color: q.textStrong, fontSize: 18, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 7),
                          Text('ابدأ من المصحف، وسيُحفظ آخر موضع تصل إليه تلقائياً.', style: TextStyle(color: q.textMuted, height: 1.6)),
                        ] else ...[
                          Text('سورة ${surahMetaByNumber(last.sura).name} — الآية ${toArabicDigits(last.aya)}', style: TextStyle(color: q.textStrong, fontSize: 19, fontWeight: FontWeight.w900)),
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
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome_rounded, color: q.accent),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text('متابعة الختمة', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
                            ),
                            Text(
                              '${toArabicDigits(reading.completedKhatmahs)} ختمة',
                              style: TextStyle(color: q.accent, fontWeight: FontWeight.w900, fontSize: 15),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'الورد اليومي المستهدف: ${toArabicDigits(reading.dailyPagesGoal)} صفحة يومياً'
                          ' (المتبقي نحو ${toArabicDigits(estimatedDays)} يوماً)',
                          style: TextStyle(color: q.textMuted, fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final goal in const [4, 10, 20, 40])
                              ChoiceChip(
                                label: Text('${toArabicDigits(goal)} ص'),
                                selected: reading.dailyPagesGoal == goal,
                                onSelected: (_) => reading.setDailyPagesGoal(goal),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: reading.incrementKhatmah,
                            icon: const Icon(Icons.verified_rounded),
                            label: const Text('تسجيل إتمام ختمة'),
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
                Card(
                  color: q.surface,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: q.border)),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.note_alt_rounded, color: q.accent),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text('الملاحظات والفوائد', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800)),
                            ),
                            TextButton.icon(
                              onPressed: () => _showAddNoteDialog(context, reading),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('إضافة'),
                            ),
                          ],
                        ),
                        if (reading.notes.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'لم تُسجّل أي ملاحظة بعد. أضف فوائدك المرتبطة بموضع قراءتك.',
                              style: TextStyle(color: q.textMuted, fontSize: 12),
                            ),
                          )
                        else
                          for (final note in reading.notes)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'سورة ${surahMetaByNumber(note.sura).name} — الآية ${toArabicDigits(note.aya)}',
                                style: TextStyle(color: q.accent, fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                              subtitle: Text(
                                note.text,
                                style: TextStyle(color: q.textStrong, height: 1.5),
                              ),
                              trailing: IconButton(
                                tooltip: 'حذف الملاحظة',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => reading.removeNote(note.id),
                              ),
                              onTap: () {
                                reading.setLastPosition(ReadingPosition(
                                  sura: note.sura,
                                  aya: note.aya,
                                  page: note.page,
                                ));
                                onOpenReader?.call();
                              },
                            ),
                      ],
                    ),
                  ),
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

class _AddNoteDialog extends StatefulWidget {
  const _AddNoteDialog({required this.surahName, required this.aya});

  final String surahName;
  final int aya;

  @override
  State<_AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<_AddNoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('إضافة ملاحظة أو فائدة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الموضع: سورة ${widget.surahName} — الآية ${toArabicDigits(widget.aya)}',
              style: TextStyle(color: context.q.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              maxLines: 4,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'اكتب فائدة أو ملاحظة تدبرية...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _controller.text),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
