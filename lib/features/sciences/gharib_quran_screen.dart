import 'package:material_ui/material_ui.dart';

import '../../core/format/arabic_numbers.dart';
import '../../core/quran/quran_metadata.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/theme/app_colors.dart';
import '../reader/reader_screen.dart';

class GharibEntry {
  const GharibEntry({
    required this.word,
    required this.meaning,
    required this.surah,
    required this.ayah,
    required this.page,
    required this.source,
  });

  final String word;
  final String meaning;
  final int surah;
  final int ayah;
  final int page;
  final String source;
}

const List<GharibEntry> gharibEntries = [
  GharibEntry(
    word: 'لَا رَيْبَ',
    meaning: 'لا شك فيه ولا تردد؛ فالمعنى أنه يقينٌ لا يتطرق إليه شك.',
    surah: 2,
    ayah: 2,
    page: 2,
    source: 'مفردات ألفاظ القرآن — الراغب الأصفهاني',
  ),
  GharibEntry(
    word: 'الْغَيْبِ',
    meaning: 'ما غاب عن الحواس والمشاهدة مما أخبر الله به ورسوله ﷺ.',
    surah: 2,
    ayah: 3,
    page: 2,
    source: 'مفردات ألفاظ القرآن — الراغب الأصفهاني',
  ),
  GharibEntry(
    word: 'الْوَسْطَىٰ',
    meaning: 'الوسط هنا: العدل والخيار الأفضل، فالمعنى أمة عدول خيار.',
    surah: 2,
    ayah: 143,
    page: 22,
    source: 'غريب القرآن — ابن قتيبة',
  ),
  GharibEntry(
    word: 'الْقَيُّومُ',
    meaning: 'القائم بنفسه المقيم لغيره، الذي لا قوام لشيء من خلقه إلا به.',
    surah: 2,
    ayah: 255,
    page: 42,
    source: 'مفردات ألفاظ القرآن — الراغب الأصفهاني',
  ),
  GharibEntry(
    word: 'لَا يَئُودُهُ',
    meaning: 'لا يثقله ولا يشق عليه حفظ السماوات والأرض.',
    surah: 2,
    ayah: 255,
    page: 42,
    source: 'غريب القرآن — ابن قتيبة',
  ),
  GharibEntry(
    word: 'شَفَا جُرُفٍ هَارٍ',
    meaning: 'حرف بناءٍ متصدّع متهافت يكاد ينهار بصاحبه.',
    surah: 9,
    ayah: 109,
    page: 204,
    source: 'غريب القرآن — ابن قتيبة',
  ),
  GharibEntry(
    word: 'الرَّقِيمِ',
    meaning: 'اللوح المكتوب فيه أسماء أصحاب الكهف وقصتهم، وقيل اسم الجبل أو الوادي.',
    surah: 18,
    ayah: 9,
    page: 294,
    source: 'مفردات ألفاظ القرآن — الراغب الأصفهاني',
  ),
  GharibEntry(
    word: 'نُكُرًا',
    meaning: 'أمراً عظيماً منكراً غير مألوف.',
    surah: 18,
    ayah: 74,
    page: 301,
    source: 'غريب القرآن — ابن قتيبة',
  ),
  GharibEntry(
    word: 'أَثَاثًا وَرِئْيًا',
    meaning: 'الأثاث: المتاع والمال، والرِّئي: الحسن في المنظر والهيئة.',
    surah: 19,
    ayah: 74,
    page: 310,
    source: 'غريب القرآن — ابن قتيبة',
  ),
  GharibEntry(
    word: 'الْبَاقِيَاتُ الصَّالِحَاتُ',
    meaning: 'الأعمال الصالحة التي يبقى ثوابها لصاحبها ولا يزول.',
    surah: 18,
    ayah: 46,
    page: 299,
    source: 'مفردات ألفاظ القرآن — الراغب الأصفهاني',
  ),
  GharibEntry(
    word: 'الصَّمَدُ',
    meaning: 'السيد الذي يُقصد في الحوائج كلها، الكامل في صفاته، الذي لا جوف له ولا يفتقر إلى أحد.',
    surah: 112,
    ayah: 2,
    page: 604,
    source: 'مفردات ألفاظ القرآن — الراغب الأصفهاني',
  ),
  GharibEntry(
    word: 'غَاسِقٍ إِذَا وَقَبَ',
    meaning: 'الليل إذا أقبل واشتد ظلامه ودخل في كل شيء.',
    surah: 113,
    ayah: 3,
    page: 604,
    source: 'غريب القرآن — ابن قتيبة',
  ),
  GharibEntry(
    word: 'الْوَسْوَاسِ الْخَنَّاسِ',
    meaning: 'الشيطان الذي يوسوس في الصدر، ويخنس أي يتأخر وينقبض عند ذكر الله.',
    surah: 114,
    ayah: 4,
    page: 604,
    source: 'مفردات ألفاظ القرآن — الراغب الأصفهاني',
  ),
];

class GharibQuranScreen extends StatefulWidget {
  const GharibQuranScreen({super.key});

  @override
  State<GharibQuranScreen> createState() => _GharibQuranScreenState();
}

class _GharibQuranScreenState extends State<GharibQuranScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _normalize(String value) => value
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .trim();

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final normalizedQuery = _normalize(_query);
    final filtered = gharibEntries.where((entry) {
      if (normalizedQuery.isEmpty) return true;
      return _normalize(entry.word).contains(normalizedQuery) ||
          _normalize(entry.meaning).contains(normalizedQuery) ||
          _normalize(surahMetaByNumber(entry.surah).name).contains(normalizedQuery);
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: q.background,
        appBar: AppBar(title: const Text('غريب القرآن ومعاني الكلمات'), centerTitle: true),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: 'ابحث عن كلمة أو معنى أو سورة...',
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
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final entry = filtered[index];
                  final surahName = surahMetaByNumber(entry.surah).name;
                  return Card(
                    color: q.surface,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: q.border),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.word,
                                  style: TextStyle(
                                    color: q.accent,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  ReadingScope.of(context).setLastPosition(
                                    ReadingPosition(
                                      sura: entry.surah,
                                      aya: entry.ayah,
                                      page: entry.page,
                                    ),
                                  );
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const ReaderScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.menu_book_rounded, size: 16),
                                label: Text(
                                  'سورة $surahName : ${toArabicDigits(entry.ayah)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            entry.meaning,
                            style: TextStyle(color: q.textStrong, height: 1.55, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'المصدر: ${entry.source}',
                            style: TextStyle(color: q.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
