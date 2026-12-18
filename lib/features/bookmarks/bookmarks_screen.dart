import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/empty_state.dart';

/// تبويب المحفوظات: العلامات المرجعية (أرقام السورة والآية فقط).
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key, required this.onOpenReader});

  final VoidCallback onOpenReader;

  @override
  Widget build(BuildContext context) {
    final reading = ReadingScope.of(context);
    final q = context.q;
    final bookmarks = reading.bookmarks;
    if (bookmarks.isEmpty) {
      return const EmptyState(
        title: 'المحفوظات',
        icon: Icons.bookmark_rounded,
        message: 'ستجد هنا العلامات المرجعية التي تضيفها أثناء القراءة (اضغط مطولاً على الآية).',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 14),
          child: Text('المحفوظات', style: TextStyle(color: q.textStrong, fontSize: 28, fontWeight: FontWeight.w800)),
        ),
        for (final bookmark in bookmarks)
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
                leading: Icon(Icons.bookmark_rounded, color: q.accent),
                title: Text(
                  'السورة ${toArabicDigits(bookmark.sura)} · الآية ${toArabicDigits(bookmark.aya)}',
                  style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700),
                ),
                subtitle: bookmark.page == null
                    ? null
                    : Text('صفحة ${toArabicDigits(bookmark.page!)}', style: TextStyle(color: q.textMuted)),
                trailing: IconButton(
                  tooltip: 'حذف العلامة',
                  icon: Icon(Icons.delete_outline_rounded, color: q.textMuted),
                  onPressed: () => reading.removeBookmark(bookmark),
                ),
                onTap: () {
                  reading.setLastPosition(ReadingPosition(sura: bookmark.sura, aya: bookmark.aya, page: bookmark.page));
                  onOpenReader();
                },
              ),
            ),
          ),
      ],
    );
  }
}
