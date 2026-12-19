import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/empty_state.dart';

/// قائمة الآيات التي سجلها القارئ للحفظ على هذا الجهاز.
class MemorizedScreen extends StatelessWidget {
  const MemorizedScreen({super.key, required this.onOpenReader});

  final VoidCallback onOpenReader;

  @override
  Widget build(BuildContext context) {
    final reading = ReadingScope.of(context);
    final q = context.q;
    final items = reading.memorized.toList()
      ..sort((a, b) {
        final surah = a.sura.compareTo(b.sura);
        return surah != 0 ? surah : a.aya.compareTo(b.aya);
      });

    if (items.isEmpty) {
      return const EmptyState(
        title: 'الحفظ والمراجعة',
        icon: Icons.school_rounded,
        message: 'سجّل الآيات للحفظ بالنقر مرتين على رقم الآية أثناء القراءة، وستظهر هنا لمتابعتها.',
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
            child: Text(
              'الحفظ والمراجعة',
              style: TextStyle(color: q.textStrong, fontSize: 27, fontWeight: FontWeight.w900),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
            child: Text(
              'لديك ${toArabicDigits(items.length)} آية مسجلة للحفظ على هذا الجهاز.',
              style: TextStyle(color: q.textMuted),
            ),
          ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                color: q.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: q.border),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: q.tintA,
                    child: Icon(Icons.school_rounded, color: q.accent),
                  ),
                  title: Text(
                    'السورة ${toArabicDigits(item.sura)} · الآية ${toArabicDigits(item.aya)}',
                    style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800),
                  ),
                  subtitle: item.page == null
                      ? const Text('موضع محفوظ')
                      : Text('صفحة ${toArabicDigits(item.page!)}', style: TextStyle(color: q.textMuted)),
                  trailing: IconButton(
                    tooltip: 'إزالة من آيات الحفظ',
                    icon: Icon(Icons.remove_circle_outline_rounded, color: q.textMuted),
                    onPressed: () => reading.removeMemorized(item),
                  ),
                  onTap: () {
                    reading.setLastPosition(ReadingPosition(
                      sura: item.sura,
                      aya: item.aya,
                      page: item.page,
                    ));
                    onOpenReader();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}