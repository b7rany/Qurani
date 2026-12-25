import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/quran/quran_metadata.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/theme/app_colors.dart';
import '../reader/reader_screen.dart';
import '../tafsir/tafsir_screen.dart';

class QuranIndexScreen extends StatefulWidget {
  const QuranIndexScreen({super.key, this.selectPageOnly = false});

  /// When true, pops with the selected page number instead of pushing ReaderScreen.
  final bool selectPageOnly;

  @override
  State<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends State<QuranIndexScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openLocation({required int surah, required int ayah, required int page}) {
    ReadingScope.of(context).setLastPosition(
      ReadingPosition(sura: surah, aya: ayah, page: page),
    );
    if (widget.selectPageOnly) {
      Navigator.of(context).pop(page);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const ReaderScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: q.background,
          appBar: AppBar(
            title: const Text('فهرس القرآن الكريم'),
            centerTitle: true,
            bottom: const TabBar(
              tabs: [
                Tab(text: 'السور'),
                Tab(text: 'الأجزاء'),
                Tab(text: 'الموضوعات'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildSurahsTab(q),
              _buildJuzsTab(q),
              _buildTopicsTab(q),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurahsTab(QuraniColors q) {
    final trimmed = _query.trim();
    final filtered = quranSurahs.where((s) {
      if (trimmed.isEmpty) return true;
      return s.name.contains(trimmed) ||
          s.number.toString() == trimmed ||
          toArabicDigits(s.number) == trimmed;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: 'ابحث باسم السورة أو رقمها...',
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'مسح',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
            style: TextStyle(color: q.textStrong),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final surah = filtered[index];
              return Card(
                color: q.surface,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: q.border),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: q.tintA,
                    child: Text(
                      toArabicDigits(surah.number),
                      style: TextStyle(
                        color: q.accent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  title: Text(
                    'سورة ${surah.name}',
                    style: TextStyle(
                      color: q.textStrong,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  subtitle: Text(
                    '${surah.revelationType} • ${toArabicDigits(surah.ayahCount)} آية • صفحة ${toArabicDigits(surah.startPage)}',
                    style: TextStyle(color: q.textMuted, fontSize: 12),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: q.textMuted,
                  ),
                  onTap: () => _openLocation(
                    surah: surah.number,
                    ayah: 1,
                    page: surah.startPage,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildJuzsTab(QuraniColors q) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      itemCount: quranJuzs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final juz = quranJuzs[index];
        final surah = surahMetaByNumber(juz.startSurah);
        return Card(
          color: q.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: q.border),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: q.tintB,
              child: Text(
                toArabicDigits(juz.number),
                style: TextStyle(
                  color: q.accent,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            title: Text(
              juz.name,
              style: TextStyle(
                color: q.textStrong,
                fontWeight: FontWeight.w900,
              ),
            ),
            subtitle: Text(
              'يبدأ من سورة ${surah.name} الآية ${toArabicDigits(juz.startAyah)} • صفحة ${toArabicDigits(juz.startPage)}',
              style: TextStyle(color: q.textMuted, fontSize: 12),
            ),
            trailing: Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: q.textMuted,
            ),
            onTap: () => _openLocation(
              surah: juz.startSurah,
              ayah: juz.startAyah,
              page: juz.startPage,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopicsTab(QuraniColors q) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: quranTopics.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final group = quranTopics[index];
        return Card(
          color: q.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: q.border),
          ),
          child: ExpansionTile(
            title: Text(
              group.title,
              style: TextStyle(
                color: q.textStrong,
                fontWeight: FontWeight.w900,
              ),
            ),
            subtitle: Text(
              group.description,
              style: TextStyle(color: q.textMuted, fontSize: 12),
            ),
            children: [
              for (final ref in group.references)
                ListTile(
                  dense: true,
                  leading: Icon(Icons.menu_book_rounded, color: q.accent, size: 20),
                  title: Text(
                    ref.label,
                    style: TextStyle(
                      color: q.textStrong,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'صفحة ${toArabicDigits(ref.page)}',
                    style: TextStyle(color: q.textMuted, fontSize: 11),
                  ),
                  trailing: IconButton(
                    tooltip: 'التفسير',
                    icon: Icon(Icons.auto_stories_outlined, color: q.accent),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TafsirScreen(
                          initialSurah: ref.surah,
                          initialAyah: ref.ayah,
                        ),
                      ),
                    ),
                  ),
                  onTap: () => _openLocation(
                    surah: ref.surah,
                    ayah: ref.ayah,
                    page: ref.page,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
