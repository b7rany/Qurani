import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AllahNamesScreen extends StatefulWidget {
  const AllahNamesScreen({super.key});

  @override
  State<AllahNamesScreen> createState() => _AllahNamesScreenState();
}

class _AllahNamesScreenState extends State<AllahNamesScreen> {
  late final Future<List<Map<String, dynamic>>> _namesFuture =
      _loadNames();
  String _query = '';

  Future<List<Map<String, dynamic>>> _loadNames() async {
    final raw = await rootBundle.loadString(
      'assets/quran/asma_allah_alhusna.json',
    );
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('أسماء الله الحسنى')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _namesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('تعذر تحميل أسماء الله الحسنى.'));
          }
          final names = snapshot.data!
              .where((item) {
                final query = _query.trim();
                if (query.isEmpty) return true;
                final name = (item['name_arabic'] ?? item['name'] ?? '')
                    .toString();
                final meaning = (item['meaning'] ?? '').toString();
                return name.contains(query) || meaning.contains(query);
              })
              .toList(growable: false);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم الله أو بمعناه',
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${names.length} من 99 اسماً',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: names.length,
                  itemBuilder: (context, index) {
                    final item = names[index];
                    final name = (item['name_arabic'] ?? item['name'] ?? '')
                        .toString();
                    final meaning = (item['meaning'] ?? '').toString();
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text('${item['id'] ?? index + 1}'),
                        ),
                        title: Text(
                          name,
                          textAlign: TextAlign.right,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          meaning,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => _showDetails(context, item),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDetails(BuildContext context, Map<String, dynamic> item) {
    final theme = Theme.of(context);
    final name = (item['name_arabic'] ?? item['name'] ?? '').toString();
    final meaning = (item['meaning'] ?? '').toString();
    final explanation = (item['explanation'] ?? '').toString();
    final evidences = item['quran_evidence'] as List<dynamic>? ?? const [];
    final hadiths = item['hadith_evidence'] as List<dynamic>? ?? const [];
    final sources = item['sources'] as List<dynamic>? ?? const [];
    final reference = item['book_reference'] as Map<String, dynamic>?;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.95,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(name, textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              )),
            const SizedBox(height: 14),
            Text('المعنى', style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            )),
            const SizedBox(height: 6),
            Text(meaning, textAlign: TextAlign.right),
            if (explanation.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('الشرح', style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 6),
              Text(explanation, textAlign: TextAlign.right),
            ],
            if (evidences.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('الشواهد من القرآن', style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              )),
              for (final evidence in evidences)
                _EvidenceTile(
                  text: (evidence as Map)['text']?.toString() ?? '',
                  source: evidence['source']?.toString(),
                ),
            ],
            if (hadiths.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('الشواهد من السنة', style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              )),
              for (final hadith in hadiths)
                _EvidenceTile(
                  text: (hadith as Map)['text']?.toString() ?? '',
                  source: hadith['source']?.toString(),
                ),
            ],
            if (sources.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('المراجع', style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              )),
              for (final source in sources)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text('• $source', textAlign: TextAlign.right),
                ),
            ],
            if (reference != null) ...[
              const SizedBox(height: 12),
              Text(
                'المرجع: ${reference['chapter'] ?? ''}، ص ${reference['page'] ?? ''}',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.right,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EvidenceTile extends StatelessWidget {
  const _EvidenceTile({required this.text, this.source});

  final String text;
  final String? source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text, textAlign: TextAlign.right),
            if (source != null && source!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(source!, textAlign: TextAlign.right,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.secondary,
                )),
            ],
          ],
        ),
      ),
    );
  }
}
