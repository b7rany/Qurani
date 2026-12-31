import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'qurani_database.dart';

/// Manual, user-initiated transfer of personal Qurani data.
/// Quran text and downloaded study/audio content are intentionally excluded.
class QuraniDataTransfer {
  QuraniDataTransfer._();

  static const formatVersion = 1;
  static const _ayahCounts = <int>[
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52,
    99, 128, 111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88,
    69, 60, 34, 30, 73, 54, 45, 83, 182, 88, 75, 85, 54, 53, 89,
    59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22,
    24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20,
    56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26,
    30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5,
    4, 7, 3, 6, 3, 5, 4, 5, 6,
  ];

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
    final rowsByTable = <String, List<Map<String, Object?>>>{};
    for (final table in _tables) {
      rowsByTable[table] = await db.query(table);
    }
    _validateRelationships(rowsByTable);

    final data = <String, Object?>{
      'format': 'qurani-personal-data',
      'formatVersion': formatVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'data': rowsByTable,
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
    if (_tables.any((table) => !rawData.containsKey(table))) {
      throw const FormatException('النسخة الاحتياطية ناقصة ولا تحتوي جميع أقسام البيانات.');
    }
    final rowsByTable = <String, List<Map<String, Object?>>>{};
    var totalRows = 0;
    for (final table in _tables) {
      final rawRows = rawData[table];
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
    _validateRelationships(rowsByTable);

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

  static void _validateRelationships(
    Map<String, List<Map<String, Object?>>> rows,
  ) {
    final favoriteListIds = rows['favorite_lists']!
        .map((row) => row['id'])
        .toSet();
    final collectionIds = rows['verse_collections']!
        .map((row) => row['id'])
        .toSet();
    for (final row in rows['favorite_list_items']!) {
      if (!favoriteListIds.contains(row['list_id'])) {
        throw const FormatException('عنصر مفضلة يشير إلى قائمة غير موجودة.');
      }
    }
    for (final row in rows['collection_verses']!) {
      if (!collectionIds.contains(row['collection_id'])) {
        throw const FormatException('آية تشير إلى مجموعة غير موجودة.');
      }
    }
  }

  static void _validateRow(String table, Map<String, Object?> row) {
    const requiredFields = <String, Set<String>>{
      'reading_position': {'id', 'surah_number', 'ayah_number', 'view_mode', 'updated_at'},
      'bookmarks': {'surah_number', 'ayah_number', 'created_at'},
      'favorites': {'surah_number', 'ayah_number', 'created_at'},
      'favorite_lists': {'id', 'name', 'created_at'},
      'favorite_list_items': {'list_id', 'surah_number', 'ayah_number', 'created_at'},
      'verse_collections': {'id', 'name', 'created_at', 'updated_at'},
      'collection_verses': {'collection_id', 'surah_number', 'ayah_number', 'added_at'},
      'memorization_progress': {'surah_number', 'ayah_number', 'status', 'updated_at'},
      'personal_stats': {'stat_key', 'stat_value', 'updated_at'},
    };
    if (requiredFields[table]!.any((field) => !row.containsKey(field) || row[field] == null)) {
      throw FormatException('حقول إلزامية مفقودة في $table.');
    }
    int? integer(String key) {
      final value = row[key];
      return value is int ? value : null;
    }

    void validateVerse() {
      final surah = integer('surah_number');
      final ayah = integer('ayah_number');
      if (surah == null || surah < 1 || surah > 114 ||
          ayah == null || ayah < 1 || ayah > _ayahCounts[surah - 1]) {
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
