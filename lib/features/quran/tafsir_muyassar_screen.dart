import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'quran_data.dart';

class TafsirMuyassarEntry {
  const TafsirMuyassarEntry({
    required this.surahNumber,
    required this.ayahNumber,
    required this.text,
  });

  final int surahNumber;
  final int ayahNumber;
  final String text;

  factory TafsirMuyassarEntry.fromJson(Map<String, dynamic> json) {
    return TafsirMuyassarEntry(
      surahNumber: int.parse(json['number'].toString()),
      ayahNumber: int.parse(json['aya'].toString()),
      text: json['text'] as String,
    );
  }
}

class TafsirMuyassarData {
  TafsirMuyassarData._(this.entriesBySurah);

  final Map<int, List<TafsirMuyassarEntry>> entriesBySurah;

  static Future<TafsirMuyassarData>? _instance;

  static Future<TafsirMuyassarData> load() {
    return _instance ??= _load();
  }

  static Future<TafsirMuyassarData> _load() async {
    final raw = await rootBundle.loadString('assets/quran/tafseer.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    final grouped = <int, List<TafsirMuyassarEntry>>{};

    for (final value in decoded) {
      final entry = TafsirMuyassarEntry.fromJson(
        value as Map<String, dynamic>,
      );
      if (entry.surahNumber < 1 ||
          entry.surahNumber > 114 ||
          entry.ayahNumber < 1 ||
          entry.text.trim().isEmpty) {
        throw const FormatException('Invalid Tafsir Al-Muyassar entry.');
      }
      grouped.putIfAbsent(entry.surahNumber, () => <TafsirMuyassarEntry>[]);
      if (grouped[entry.surahNumber]!
          .any((item) => item.ayahNumber == entry.ayahNumber)) {
        throw const FormatException('Duplicate Tafsir Al-Muyassar ayah.');
      }
      grouped[entry.surahNumber]!.add(entry);
    }

    if (decoded.length != 6236 ||
        grouped.length != 114 ||
        grouped.values.any((items) => items.isEmpty)) {
      throw const FormatException('Tafsir Al-Muyassar data is incomplete.');
    }

    for (final items in grouped.values) {
      items.sort((a, b) => a.ayahNumber.compareTo(b.ayahNumber));
    }

    return TafsirMuyassarData._(grouped);
  }
}

class TafsirMuyassarScreen extends StatefulWidget {
  const TafsirMuyassarScreen({super.key, this.initialSurah = 1});

  final int initialSurah;

  @override
  State<TafsirMuyassarScreen> createState() => _TafsirMuyassarScreenState();
}

class _TafsirMuyassarScreenState extends State<TafsirMuyassarScreen> {
  late int _surahNumber = widget.initialSurah.clamp(1, 114).toInt();
  final TextEditingController _searchController = TextEditingController();
  late final Future<List<Object>> _content = Future.wait<Object>([
    QuranData.load(),
    TafsirMuyassarData.load(),
  ]);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التفسير الميسر')),
      body: FutureBuilder<List<Object>>(
        future: _content,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('تعذر فتح بيانات التفسير المضمّنة.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final quran = snapshot.data![0] as QuranData;
          final tafsir = snapshot.data![1] as TafsirMuyassarData;
          final surahs = quran.surahs;
          final selectedSurah = surahs[_surahNumber - 1];
          final entries =
              tafsir.entriesBySurah[_surahNumber] ?? const <TafsirMuyassarEntry>[];
          final query = _searchController.text.trim();
          final filtered = query.isEmpty
              ? entries
              : entries.where((entry) => entry.text.contains(query)).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    DropdownButtonFormField<int>(
                      value: _surahNumber,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'اختر السورة',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.menu_book_rounded),
                      ),
                      items: [
                        for (final surah in surahs)
                          DropdownMenuItem<int>(
                            value: surah.number,
                            child: Text(
                              '${surah.number}. ${surah.name}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _surahNumber = value;
                          _searchController.clear();
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'بحث في تفسير سورة ${selectedSurah.name}',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          tooltip: 'مسح البحث',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear),
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${selectedSurah.name} • ${filtered.length} آية',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        const Icon(Icons.offline_pin, size: 18),
                        const SizedBox(width: 4),
                        const Text('متاح دون إنترنت'),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('لا توجد نتائج مطابقة.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final entry = filtered[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'الآية ${entry.ayahNumber}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  SelectableText(
                                    entry.text,
                                    textDirection: TextDirection.rtl,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(height: 1.9),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'الناشر: مجمع الملك فهد لطباعة المصحف الشريف • المصدر: QuranEnc.com • الإصدار 1.0.0',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
