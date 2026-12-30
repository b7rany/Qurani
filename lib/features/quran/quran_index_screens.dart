import 'dart:async';

import 'package:flutter/material.dart';

import 'quran_data.dart';
import 'quran_last_read_position.dart';

Future<void> openLastReadPosition(BuildContext context) async {
  final position = await QuranLastReadPosition.load();
  if (!context.mounted) return;
  if (position == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('لا توجد علامة قراءة محفوظة بعد.')),
    );
    return;
  }
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => QuranReadingScreen(
        surahNumber: position.surahNumber,
        initialAyah: position.ayahNumber,
        initialPage: position.page,
      ),
    ),
  );
}

class QuranSurahIndexScreen extends StatelessWidget {
  const QuranSurahIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('فهرس السور'),
        actions: [
          IconButton(
            tooltip: 'العودة إلى آخر قراءة',
            onPressed: () => openLastReadPosition(context),
            icon: const Icon(Icons.bookmark_added_outlined),
          ),
        ],
      ),
      body: FutureBuilder<QuranData>(
        future: QuranData.load(),
        initialData: QuranData.cachedData,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _QuranLoadError(error: snapshot.error);
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final surahs = snapshot.data!.surahs;
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            itemCount: surahs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final surah = surahs[index];
              return Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                    child: Text('${surah.number}'),
                  ),
                  title: Text(
                    surah.name,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${surah.ayahCount} آية • ${surah.revelationType == 'Meccan' ? 'مكية' : 'مدنية'}',
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => QuranReadingScreen(surahNumber: surah.number),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class QuranAyahIndexScreen extends StatefulWidget {
  const QuranAyahIndexScreen({super.key});

  @override
  State<QuranAyahIndexScreen> createState() => _QuranAyahIndexScreenState();
}

class _QuranAyahIndexScreenState extends State<QuranAyahIndexScreen> {
  int _selectedSurah = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('فهرس الآيات'),
        actions: [
          IconButton(
            tooltip: 'العودة إلى آخر قراءة',
            onPressed: () => openLastReadPosition(context),
            icon: const Icon(Icons.bookmark_added_outlined),
          ),
        ],
      ),
      body: FutureBuilder<QuranData>(
        future: QuranData.load(),
        initialData: QuranData.cachedData,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _QuranLoadError(error: snapshot.error);
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final surahs = snapshot.data!.surahs;
          final selected = surahs[_selectedSurah - 1];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: DropdownButtonFormField<int>(
                  value: _selectedSurah,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'اختر السورة',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final surah in surahs)
                      DropdownMenuItem(
                        value: surah.number,
                        child: Text('${surah.number}. ${surah.name}'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedSurah = value);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'آيات سورة ${selected.name} — ${selected.ayahCount} آية',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                  itemCount: selected.ayahCount,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) => Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                        child: Text('${index + 1}'),
                      ),
                      title: Text(
                        selected.ayahs[index],
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'QuraniUthmanic',
                          fontSize: 21,
                          height: 1.9,
                        ),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QuranReadingScreen(
                            surahNumber: selected.number,
                            initialAyah: index + 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class QuranReadingScreen extends StatefulWidget {
  const QuranReadingScreen({
    super.key,
    required this.surahNumber,
    this.initialAyah = 1,
    this.initialPage,
  });

  final int surahNumber;
  final int initialAyah;
  final int? initialPage;

  @override
  State<QuranReadingScreen> createState() => _QuranReadingScreenState();
}

class _QuranReadingScreenState extends State<QuranReadingScreen> {
  late final Future<_QuranReadingResources> _resources;
  PageController? _pageController;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _resources = _loadResources();
  }

  Future<_QuranReadingResources> _loadResources() async {
    final data = await QuranData.load();
    final pageIndex = await QuranPageIndex.load();
    return _QuranReadingResources(data: data, pageIndex: pageIndex);
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  Future<void> _saveCurrentPage(QuranPageIndex pageIndex) async {
    final firstAyah = pageIndex.page(_currentPage).ayahs.first;
    await QuranLastReadPosition.save(
      page: _currentPage,
      surahNumber: firstAyah.surahNumber,
      ayahNumber: firstAyah.ayahNumber,
    );
  }

  void _onPageChanged(int index, QuranPageIndex pageIndex) {
    setState(() => _currentPage = index + 1);
    unawaited(_saveCurrentPage(pageIndex));
  }

  String _arabicNumber(int number) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return number.toString().split('').map((digit) {
      return digits[int.parse(digit)];
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    final cachedData = QuranData.cachedData;
    final cachedPageIndex = QuranPageIndex.cachedData;
    final cachedResources = cachedData != null && cachedPageIndex != null
        ? _QuranReadingResources(data: cachedData, pageIndex: cachedPageIndex)
        : null;

    return FutureBuilder<_QuranReadingResources>(
      future: _resources,
      initialData: cachedResources,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Scaffold(body: _QuranLoadError(error: snapshot.error));
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final data = snapshot.data!.data;
        final pageIndex = snapshot.data!.pageIndex;
        final initialPage = (widget.initialPage ??
                pageIndex.pageForAyah(widget.surahNumber, widget.initialAyah))
            .clamp(1, 604)
            .toInt();

        if (_pageController == null) {
          _currentPage = initialPage;
          _pageController = PageController(initialPage: initialPage - 1);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) unawaited(_saveCurrentPage(pageIndex));
          });
        }

        final currentSurah = data.surahs[
          pageIndex.page(_currentPage).ayahs.first.surahNumber - 1
        ];

        return Scaffold(
          appBar: AppBar(
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('القراءة النصية', style: Theme.of(context).textTheme.titleMedium),
                Text('سورة ${currentSurah.name}', style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'حفظ علامة القراءة الحالية',
                onPressed: () async {
                  await _saveCurrentPage(pageIndex);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم حفظ موضع القراءة.')),
                  );
                },
                icon: const Icon(Icons.bookmark_add_outlined),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  key: const ValueKey('quran-text-pages'),
                  controller: _pageController,
                  itemCount: pageIndex.pages.length,
                  onPageChanged: (index) => _onPageChanged(index, pageIndex),
                  itemBuilder: (context, index) => _QuranTextPage(
                    page: pageIndex.page(index + 1),
                    data: data,
                    arabicNumber: _arabicNumber,
                    firstVisibleAyah: index + 1 == initialPage &&
                            widget.initialPage == null
                        ? QuranAyahReference(
                            surahNumber: widget.surahNumber,
                            ayahNumber: widget.initialAyah,
                          )
                        : null,
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'الصفحة السابقة',
                        onPressed: _currentPage > 1
                            ? () => _pageController!.previousPage(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeInOut,
                                )
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'الصفحة ${_arabicNumber(_currentPage)} من ٦٠٤',
                            key: const ValueKey('quran-page-number'),
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'الصفحة التالية',
                        onPressed: _currentPage < 604
                            ? () => _pageController!.nextPage(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeInOut,
                                )
                            : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuranReadingResources {
  const _QuranReadingResources({required this.data, required this.pageIndex});
  final QuranData data;
  final QuranPageIndex pageIndex;
}

class _QuranTextPage extends StatelessWidget {
  const _QuranTextPage({
    required this.page,
    required this.data,
    required this.arabicNumber,
    this.firstVisibleAyah,
  });

  final QuranMushafPage page;
  final QuranData data;
  final String Function(int) arabicNumber;
  final QuranAyahReference? firstVisibleAyah;

  static const _paper = Color(0xFFFFF9EB);
  static const _ink = Color(0xFF211B16);
  static const _green = Color(0xFF356B45);
  static const _basmala = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';

  int _juzForPage(int pageNumber) {
    const starts = <int>[
      1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
      201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
      402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
    ];
    for (var i = starts.length - 1; i >= 0; i--) {
      if (pageNumber >= starts[i]) return i + 1;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final visibleAyahs = page.ayahs.where((reference) {
      final start = firstVisibleAyah;
      if (start == null) return true;
      if (reference.surahNumber != start.surahNumber) {
        return reference.surahNumber > start.surahNumber;
      }
      return reference.ayahNumber >= start.ayahNumber;
    }).toList(growable: false);

    final grouped = <int, List<QuranAyahReference>>{};
    for (final reference in visibleAyahs) {
      grouped.putIfAbsent(reference.surahNumber, () => []).add(reference);
    }
    final firstSurah = visibleAyahs.first.surahNumber;
    final surah = data.surahs[firstSurah - 1];
    final theme = Theme.of(context);

    return ColoredBox(
      color: _paper,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  surah.name,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'الجزء ${arabicNumber(_juzForPage(page.number))}',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _paper,
                  border: Border.all(color: const Color(0xFFD8C9A8), width: 0.8),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final entry in grouped.entries) ...[
                          if (entry.value.first.ayahNumber == 1)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 15, top: 5),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: _green, width: 1.5),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Text(
                                  'سُورَةُ ${data.surahs[entry.key - 1].name}',
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    color: _ink,
                                    fontSize: 23,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          if (entry.key != 1 &&
                              entry.key != 9 &&
                              entry.value.first.ayahNumber == 1)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8, top: 2),
                              child: SizedBox(
                                width: double.infinity,
                                child: Text(
                                  _basmala,
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    fontFamily: 'QuraniUthmanic',
                                    color: _ink,
                                    fontSize: 22,
                                    height: 1.8,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          Text.rich(
                            TextSpan(
                              children: [
                                for (final reference in entry.value) ...[
                                  TextSpan(
                                    text: data.surahs[reference.surahNumber - 1]
                                        .ayahs[reference.ayahNumber - 1],
                                  ),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 3),
                                      child: Container(
                                        width: 25,
                                        height: 25,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: _green, width: 1.2),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          arabicNumber(reference.ayahNumber),
                                          style: const TextStyle(
                                            color: _green,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const TextSpan(text: ' '),
                                ],
                              ],
                            ),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontFamily: 'QuraniUthmanic',
                              color: _ink,
                              fontSize: 25,
                              height: 2.15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 13),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8E4D2),
                border: Border.all(color: _green, width: 1.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                arabicNumber(page.number),
                style: const TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuranLoadError extends StatelessWidget {
  const _QuranLoadError({this.error});
  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'تعذر تحميل بيانات القرآن.\n${error ?? 'خطأ غير معروف'}',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
