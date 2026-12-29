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
                        style: const TextStyle(fontSize: 21, height: 1.9),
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
  double _fontSize = 27;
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
              IconButton(
                tooltip: 'تصغير الخط',
                onPressed: () => setState(
                  () => _fontSize = (_fontSize - 2).clamp(18, 40).toDouble(),
                ),
                icon: const Icon(Icons.text_decrease_rounded),
              ),
              IconButton(
                tooltip: 'تكبير الخط',
                onPressed: () => setState(
                  () => _fontSize = (_fontSize + 2).clamp(18, 40).toDouble(),
                ),
                icon: const Icon(Icons.text_increase_rounded),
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
                    fontSize: _fontSize,
                    arabicNumber: _arabicNumber,
                    highlightedSurah: index + 1 == initialPage ? widget.surahNumber : null,
                    highlightedAyah: index + 1 == initialPage ? widget.initialAyah : null,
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
    required this.fontSize,
    required this.arabicNumber,
    this.highlightedSurah,
    this.highlightedAyah,
  });

  final QuranMushafPage page;
  final QuranData data;
  final double fontSize;
  final String Function(int) arabicNumber;
  final int? highlightedSurah;
  final int? highlightedAyah;

  @override
  Widget build(BuildContext context) {
    final grouped = <int, List<QuranAyahReference>>{};
    for (final reference in page.ayahs) {
      grouped.putIfAbsent(reference.surahNumber, () => []).add(reference);
    }
    final theme = Theme.of(context);
    final markerColor = theme.colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        children: [
          for (final entry in grouped.entries) ...[
            if (entry.key != page.ayahs.first.surahNumber &&
                entry.value.first.ayahNumber == 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 4),
                child: Text(
                  'سورة ${data.surahs[entry.key - 1].name}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            if (entry.value.first.ayahNumber == 1 && entry.key != 1 && entry.key != 9)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: fontSize * 0.88, height: 1.8),
                ),
              ),
            Text.rich(
              TextSpan(
                children: [
                  for (final reference in entry.value) ...[
                    TextSpan(
                      text: data.surahs[reference.surahNumber - 1]
                          .ayahs[reference.ayahNumber - 1],
                      style: reference.surahNumber == highlightedSurah &&
                              reference.ayahNumber == highlightedAyah
                          ? TextStyle(
                              backgroundColor: markerColor.withValues(alpha: 0.16),
                            )
                          : null,
                    ),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Container(
                          width: fontSize * 1.05,
                          height: fontSize * 1.05,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: reference.surahNumber == highlightedSurah &&
                                    reference.ayahNumber == highlightedAyah
                                ? markerColor.withValues(alpha: 0.14)
                                : null,
                            border: Border.all(
                              color: markerColor,
                              width: reference.surahNumber == highlightedSurah &&
                                      reference.ayahNumber == highlightedAyah
                                  ? 2.2
                                  : 1.4,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            arabicNumber(reference.ayahNumber),
                            style: TextStyle(
                              color: markerColor,
                              fontSize: fontSize * 0.43,
                              height: 1,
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
              textAlign: TextAlign.justify,
              style: TextStyle(fontSize: fontSize, height: 2.0, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
          ],
        ],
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
