import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/database/qurani_database.dart';
import '../quran/quran_data.dart';

class QuraniStatisticsScreen extends StatelessWidget {
  const QuraniStatisticsScreen({super.key, this.memorizationOnly = false});

  final bool memorizationOnly;

  Future<Map<String, Object?>> _load() async {
    final db = await QuraniDatabase.instance.database;
    final position = await QuraniDatabase.instance.getReadingPosition();
    final progress = await db.rawQuery(
      'SELECT status, COUNT(*) AS total FROM memorization_progress GROUP BY status',
    );
    final bookmarkCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM bookmarks'),
    ) ?? 0;
    final favoriteCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM favorites'),
    ) ?? 0;
    final collectionCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM verse_collections'),
    ) ?? 0;
    return {
      'position': position,
      'progress': progress,
      'bookmarks': bookmarkCount,
      'favorites': favoriteCount,
      'collections': collectionCount,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(memorizationOnly ? 'إحصائيات الحفظ' : 'إحصائيات القراءة'),
      ),
      body: FutureBuilder<Map<String, Object?>>(
        future: _load(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('تعذر تحميل الإحصاءات المحلية.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          final position = data['position'] as Map<String, Object?>?;
          final progress = data['progress'] as List<Map<String, Object?>>;
          final totals = <String, int>{
            for (final row in progress)
              row['status'] as String: (row['total'] as num).toInt(),
          };
          final memorized = totals['memorized'] ?? 0;
          final reviewing = totals['reviewing'] ?? 0;
          final learning = totals['learning'] ?? 0;
          final total = memorized + reviewing + learning;

          if (memorizationOnly) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _MetricCard(label: 'إجمالي الآيات المتابعة', value: '$total'),
                _MetricCard(label: 'آيات محفوظة', value: '$memorized'),
                _MetricCard(label: 'قيد المراجعة', value: '$reviewing'),
                _MetricCard(label: 'قيد التعلم', value: '$learning'),
                const SizedBox(height: 12),
                const Text(
                  'تُحسب الأرقام من حالات الحفظ التي سجلتها يدوياً لكل آية، '
                  'ولا تُعدّ تقديراً تلقائياً لما قرأته أو حفظته.',
                  textAlign: TextAlign.center,
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('موضع القراءة المحفوظ',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      if (position == null)
                        const Text('لم يُحفظ موضع قراءة بعد.')
                      else
                        FutureBuilder<QuranData>(
                          future: QuranData.load(),
                          builder: (context, quran) {
                            if (!quran.hasData) {
                              return const LinearProgressIndicator();
                            }
                            final surahNumber =
                                (position['surah_number'] as num).toInt();
                            final ayahNumber =
                                (position['ayah_number'] as num).toInt();
                            final surah = quran.data!.surahs[surahNumber - 1];
                            return Text(
                              'سورة ${surah.name} — الآية $ayahNumber',
                              style: Theme.of(context).textTheme.titleLarge,
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
              _MetricCard(label: 'العلامات المرجعية', value: '${data['bookmarks']}'),
              _MetricCard(label: 'الآيات في المفضلة العامة', value: '${data['favorites']}'),
              _MetricCard(label: 'مجموعات الآيات الشخصية', value: '${data['collections']}'),
              _MetricCard(label: 'آيات مسجلة في الحفظ والمراجعة', value: '$total'),
              const SizedBox(height: 12),
              const Text(
                'هذه إحصاءات للبيانات المسجلة محلياً فقط. لا يسجل التطبيق حالياً '
                'مدة القراءة أو عدد الصفحات المقروءة تلقائياً، لذلك لا يعرض '
                'أرقاماً تقديرية غير موثوقة.',
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      ),
    );
  }
}
