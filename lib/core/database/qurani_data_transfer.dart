import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'qurani_database.dart';

/// Manual, user-initiated transfer of personal Qurani data.
/// Quran text and downloaded study/audio content are intentionally excluded.
class QuraniDataTransfer {
  QuraniDataTransfer._();

  static const formatVersion = 1;
  static const _tables = <String>[
    'reading_position',
    'bookmarks',
    'favorites',
    'favorite_lists',
    'favorite_list_items',
    'verse_collections',
    'collection_verses',
    'memorization_progress',
    'personal_stats',
  ];

  static Future<String> exportJson() async {
    final db = await QuraniDatabase.instance.database;
    final data = <String, Object?>{
      'format': 'qurani-personal-data',
      'formatVersion': formatVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'data': <String, Object?>{
        for (final table in _tables) table: await db.query(table),
      },
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Validates the entire backup before replacing any existing personal data.
  /// The replacement is atomic: a failed insert rolls the transaction back.
  static Future<int> importJson(String source) async {
    final decoded = jsonDecode(source);
    if (decoded is! Map) {
      throw const FormatException('ملف النسخة الاحتياطية غير صالح.');
    }
    if (decoded['format'] != 'qurani-personal-data' ||
        decoded['formatVersion'] != formatVersion ||
        decoded['data'] is! Map) {
      throw const FormatException('صيغة النسخة الاحتياطية أو إصدارها غير مدعوم.');
    }

    final rawData = decoded['data'] as Map;
    final rowsByTable = <String, List<Map<String, Object?>>>{};
    var totalRows = 0;
    for (final table in _tables) {
      final rawRows = rawData[table];
      if (rawRows == null) {
        rowsByTable[table] = <Map<String, Object?>>[];
        continue;
      }
      if (rawRows is! List || rawRows.any((row) => row is! Map)) {
        throw FormatException('بيانات الجدول $table غير صالحة.');
      }
      final rows = rawRows
          .map((row) => Map<String, Object?>.from(row as Map))
          .toList(growable: false);
      for (final row in rows) {
        _validateRow(table, row);
      }
      rowsByTable[table] = rows;
      totalRows += rows.length;
    }

    final db = await QuraniDatabase.instance.database;
    await db.transaction((txn) async {
      // Delete child rows before their parents to respect foreign keys.
      for (final table in [
        'favorite_list_items',
        'collection_verses',
        'bookmarks',
        'favorites',
        'favorite_lists',
        'verse_collections',
        'memorization_progress',
        'reading_position',
        'personal_stats',
      ]) {
        await txn.delete(table);
      }

      // Parent tables are restored before their dependent rows.
      for (final table in _tables) {
        for (final row in rowsByTable[table]!) {
          await txn.insert(table, row, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }
    });
    return totalRows;
  }

  static void _validateRow(String table, Map<String, Object?> row) {
    int? integer(String key) {
      final value = row[key];
      return value is int ? value : null;
    }

    void validateVerse() {
      final surah = integer('surah_number');
      final ayah = integer('ayah_number');
      if (surah == null || surah < 1 || surah > 114 || ayah == null || ayah < 1) {
        throw FormatException('مرجع آية غير صالح في $table.');
      }
    }

    if (table == 'reading_position' ||
        table == 'bookmarks' ||
        table == 'favorites' ||
        table == 'favorite_list_items' ||
        table == 'collection_verses' ||
        table == 'memorization_progress') {
      validateVerse();
    }
    if (table == 'reading_position') {
      final page = row['page_number'];
      if (row['id'] != 1 ||
          (page != null && (page is! int || page < 1 || page > 604)) ||
          !const {'text', 'mushaf'}.contains(row['view_mode'])) {
        throw const FormatException('موضع القراءة في النسخة الاحتياطية غير صالح.');
      }
    }
    if (table == 'memorization_progress' &&
        !const {'memorized', 'reviewing', 'learning'}.contains(row['status'])) {
      throw const FormatException('حالة الحفظ في النسخة الاحتياطية غير صالحة.');
    }
    if (table == 'favorite_lists' || table == 'verse_collections') {
      if (row['name'] is! String || (row['name'] as String).trim().isEmpty) {
        throw FormatException('اسم غير صالح في $table.');
      }
    }
    if (table == 'personal_stats' &&
        (row['stat_key'] is! String || row['stat_value'] is! String)) {
      throw const FormatException('الإحصاءات الشخصية في النسخة الاحتياطية غير صالحة.');
    }
  }
}
