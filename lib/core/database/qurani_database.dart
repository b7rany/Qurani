import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

/// Local storage for personal reading and memorization data.
class QuraniDatabase {
  QuraniDatabase._();

  static final QuraniDatabase instance = QuraniDatabase._();
  Database? _database;

  Future<Database> get database async {
    final current = _database;
    if (current != null && current.isOpen) return current;

    final root = await getDatabasesPath();
    final db = await openDatabase(
      p.join(root, QuraniDatabaseSchema.fileName),
      version: QuraniDatabaseSchema.version,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        final batch = db.batch();
        for (final statement in QuraniDatabaseSchema.createStatements) {
          batch.execute(statement);
        }
        await batch.commit(noResult: true);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Add future migrations here. Never drop personal-data tables.
      },
    );
    _database = db;
    return db;
  }

  Future<void> saveReadingPosition({
    required int surahNumber,
    required int ayahNumber,
    int? pageNumber,
    required String viewMode,
  }) async {
    _validateVerse(surahNumber, ayahNumber);
    if (pageNumber != null && (pageNumber < 1 || pageNumber > 604)) {
      throw ArgumentError.value(pageNumber, 'pageNumber');
    }
    if (viewMode != 'text' && viewMode != 'mushaf') {
      throw ArgumentError.value(viewMode, 'viewMode');
    }

    final db = await database;
    await db.insert(
      'reading_position',
      {
        'id': 1,
        'surah_number': surahNumber,
        'ayah_number': ayahNumber,
        'page_number': pageNumber,
        'view_mode': viewMode,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, Object?>?> getReadingPosition() async {
    final db = await database;
    final rows = await db.query('reading_position', where: 'id = 1', limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> addBookmark({
    required int surahNumber,
    required int ayahNumber,
    String? label,
    String? note,
  }) async {
    _validateVerse(surahNumber, ayahNumber);
    final db = await database;
    return db.insert(
      'bookmarks',
      {
        'surah_number': surahNumber,
        'ayah_number': ayahNumber,
        'label': label,
        'note': note,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<int> addFavorite({
    required int surahNumber,
    required int ayahNumber,
  }) async {
    _validateVerse(surahNumber, ayahNumber);
    final db = await database;
    return db.insert(
      'favorites',
      {
        'surah_number': surahNumber,
        'ayah_number': ayahNumber,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<int> createCollection(String name, {String? description}) async {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(name, 'name', 'اسم المجموعة مطلوب');
    }
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    return db.insert('verse_collections', {
      'name': normalized,
      'description': description?.trim(),
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<int> addVerseToCollection({
    required int collectionId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    _validateVerse(surahNumber, ayahNumber);
    final db = await database;
    return db.insert(
      'collection_verses',
      {
        'collection_id': collectionId,
        'surah_number': surahNumber,
        'ayah_number': ayahNumber,
        'added_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> updateMemorization({
    required int surahNumber,
    required int ayahNumber,
    required String status,
  }) async {
    _validateVerse(surahNumber, ayahNumber);
    const allowed = {'memorized', 'reviewing', 'learning'};
    if (!allowed.contains(status)) {
      throw ArgumentError.value(status, 'status');
    }
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.insert(
      'memorization_progress',
      {
        'surah_number': surahNumber,
        'ayah_number': ayahNumber,
        'status': status,
        'last_reviewed_at': status == 'reviewing' ? now : null,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static void _validateVerse(int surahNumber, int ayahNumber) {
    if (surahNumber < 1 || surahNumber > 114) {
      throw ArgumentError.value(surahNumber, 'surahNumber');
    }
    if (ayahNumber < 1) {
      throw ArgumentError.value(ayahNumber, 'ayahNumber');
    }
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
