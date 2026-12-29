import 'package:flutter/material.dart';

import 'quran_data.dart';

class QuranSurahIndexScreen extends StatelessWidget {
  const QuranSurahIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فهرس السور')),
      body: FutureBuilder<QuranData>(
        future: QuranData.load(),
        initialData: QuranData.cachedData,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _QuranLoadError(error: snapshot.error);
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final surahs = snapshot.data!.surahs;
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: surahs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final surah = surahs[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${surah.number}')),
                  title: Text(
                    surah.name,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    '${surah.ayahCount} آية • ${surah.revelationType == 'Meccan' ? 'مكية' : 'مدنية'}',
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => QuranReadingScreen(
                        surahNumber: surah.number,
                      ),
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
      appBar: AppBar(title: const Text('فهرس الآيات')),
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
                    if (value != null) {
                      setState(() => _selectedSurah = value);
                    }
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
                  padding: const EdgeInsets.all(12),
                  itemCount: selected.ayahCount,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (context, index) => Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text('${index + 1}')),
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
  });

  final int surahNumber;
  final int initialAyah;

  @override
  State<QuranReadingScreen> createState() => _QuranReadingScreenState();
}

class _QuranReadingScreenState extends State<QuranReadingScreen> {
  double _fontSize = 27;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuranData>(
      future: QuranData.load(),
        initialData: QuranData.cachedData,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(body: _QuranLoadError(error: snapshot.error));
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final surah = snapshot.data!.surahs[widget.surahNumber - 1];
        final initialIndex =
            (widget.initialAyah - 1).clamp(0, surah.ayahCount - 1);

        return Scaffold(
          appBar: AppBar(
            title: Text('سورة ${surah.name}'),
            actions: [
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
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
            children: [
              if (surah.number != 1 && surah.number != 9)
                const Padding(
                  padding: EdgeInsets.only(bottom: 22),
                  child: Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontSize: 25, height: 2),
                  ),
                ),
              for (var index = 0; index < surah.ayahs.length; index++)
                Container(
                  key: ValueKey('ayah-${surah.number}-${index + 1}'),
                  decoration: index == initialIndex
                      ? BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                        )
                      : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 7,
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: surah.ayahs[index],
                          style: TextStyle(
                            fontSize: _fontSize,
                            height: 2.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: '  ۝${_arabicNumber(index + 1)}  ',
                          style: TextStyle(
                            fontSize: _fontSize * 0.72,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.justify,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _arabicNumber(int number) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return number.toString().split('').map((digit) {
      return digits[int.parse(digit)];
    }).join();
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
          'تعذر تحميل بيانات القرآن.\\n${error ?? 'خطأ غير معروف'}',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
