import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TajweedRulesScreen extends StatefulWidget {
  const TajweedRulesScreen({super.key});

  @override
  State<TajweedRulesScreen> createState() => _TajweedRulesScreenState();
}

class _TajweedRulesScreenState extends State<TajweedRulesScreen> {
  late final Future<Map<String, dynamic>> _data = _load();

  Future<Map<String, dynamic>> _load() async {
    final source = await rootBundle.loadString('assets/quran/tajweed_rules.json');
    return jsonDecode(source) as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قواعد التجويد')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('تعذر تحميل قواعد التجويد: \${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data!;
          final topics = data['topics'] as List<dynamic>? ?? const [];
          final categories = data['categories'] as List<dynamic>? ?? const [];
          final hukums = data['hukums'] as List<dynamic>? ?? const [];
          final rules = data['rules'] as List<dynamic>? ?? const [];
          final stableCount = rules.where((r) => r['status'] == 'stable').length;
          final disabledCount = rules.where((r) => r['status'] == 'disabled').length;

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('رواية حفص عن عاصم • الإصدار \${data['version']}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('\${topics.length} أبواب • \${categories.length} تصنيفات • \${hukums.length} أحكام • \${rules.length} قاعدة'),
                  Text('$stableCount قاعدة مستقرة • $disabledCount قاعدة غير مفعلة آلياً', style: Theme.of(context).textTheme.bodySmall),
                ]),
              )),
              const SizedBox(height: 8),
              for (final topic in topics)
                _topicTile(
                  context,
                  topic as Map,
                  categories.where((c) => c['topic'] == topic['id']).toList(),
                  hukums,
                  rules,
                ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'مصدر corpus: Quran.ws / tajweed.quranpedia.net — CC BY 4.0. بعض القواعد منشورة لكنها غير مفعّلة آلياً أو موسومة بأنها تحتاج مراجعة؛ راجع حالتها قبل اعتمادها في التعليم أو التقييم.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _topicTile(
    BuildContext context,
    Map topic,
    List<dynamic> categories,
    List<dynamic> hukums,
    List<dynamic> rules,
  ) {
    final label = (topic['label'] as Map?)?['ar']?.toString() ?? topic['id'].toString();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        children: [
          for (final category in categories)
            _categoryTile(category as Map, hukums, rules),
        ],
      ),
    );
  }

  Widget _categoryTile(Map category, List<dynamic> hukums, List<dynamic> rules) {
    final label = (category['label'] as Map?)?['ar']?.toString() ?? category['id'].toString();
    final categoryHukums = hukums.where((h) => h['category'] == category['id']).toList();
    return ExpansionTile(
      title: Text(label),
      children: [
        for (final hukum in categoryHukums)
          _hukumTile(hukum as Map, rules),
      ],
    );
  }

  Widget _hukumTile(Map hukum, List<dynamic> rules) {
    final label = (hukum['label'] as Map?)?['ar']?.toString() ?? hukum['id'].toString();
    final scholar = (hukum['school'] as Map?)?['scholar']?.toString();
    final hukumRules = rules.where((r) => r['hukum'] == hukum['id']).toList();
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(label),
      subtitle: scholar == null ? null : Text('المدرسة: $scholar'),
      children: [
        for (final rule in hukumRules)
          _ruleTile(rule as Map),
      ],
    );
  }

  Widget _ruleTile(Map rule) {
    final label = (rule['label'] as Map?)?['ar']?.toString() ?? rule['id'].toString();
    final status = rule['status']?.toString() ?? 'unknown';
    final statusText = status == 'stable' ? 'مستقرة' : status == 'disabled' ? 'غير مفعلة آلياً' : status;
    final reason = rule['statusReason']?.toString();
    final gap = rule['gap']?.toString();
    final needsReview = rule['needsReview'] == true;
    final details = <String>[
      if (rule['case'] != null) 'النمط: \${rule['case']}',
      if (reason != null && reason.isNotEmpty) reason,
      if (gap != null && gap.isNotEmpty) 'سبب التعطيل: $gap',
      if (needsReview) 'هذه القاعدة موسومة بأنها تحتاج مراجعة مختصة.',
    ];
    return ListTile(
      dense: true,
      title: Text(label),
      subtitle: details.isEmpty ? null : Text(details.join('\n')),
      trailing: Text(statusText, style: TextStyle(
        fontSize: 11,
        color: status == 'stable' && !needsReview ? Colors.green : Theme.of(context).colorScheme.error,
      )),
    );
  }
}
