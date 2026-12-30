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
        if (oldVersion < 2) {
          await db.execute('CREATE TABLE favorite_lists (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE, created_at TEXT NOT NULL)');
          await db.execute('CREATE TABLE favorite_list_items (id INTEGER PRIMARY KEY AUTOINCREMENT, list_id INTEGER NOT NULL, surah_number INTEGER NOT NULL CHECK (surah_number BETWEEN 1 AND 114), ayah_number INTEGER NOT NULL CHECK (ayah_number >= 1), created_at TEXT NOT NULL, UNIQUE (list_id, surah_number, ayah_number), FOREIGN KEY (list_id) REFERENCES favorite_lists(id) ON DELETE CASCADE)');
          await db.execute('CREATE INDEX idx_favorite_list_items_list ON favorite_list_items(list_id)');
        }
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


  Future<List<Map<String, Object?>>> getBookmarks() async {
    final db = await database;
    return db.query('bookmarks', orderBy: 'created_at DESC');
  }

  Future<List<Map<String, Object?>>> getFavorites() async {
    final db = await database;
    return db.query('favorites', orderBy: 'created_at DESC');
  }

  Future<int> removeBookmark(int id) async {
    final db = await database;
    return db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> removeFavorite(int id) async {
    final db = await database;
    return db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> createFavoriteList(String name) async {
    final normalized = name.trim();
    if (normalized.isEmpty) throw ArgumentError('اسم قائمة المفضلة مطلوب');
    final db = await database;
    return db.insert('favorite_lists', {
      'name': normalized,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, Object?>>> getFavoriteLists() async {
    final db = await database;
    return db.query('favorite_lists', orderBy: 'name COLLATE NOCASE');
  }

  Future<List<Map<String, Object?>>> getFavoriteListItems(int listId) async {
    final db = await database;
    return db.query('favorite_list_items', where: 'list_id = ?', whereArgs: [listId], orderBy: 'created_at DESC');
  }

  Future<int> addVerseToFavoriteList({required int listId, required int surahNumber, required int ayahNumber}) async {
    _validateVerse(surahNumber, ayahNumber);
    final db = await database;
    return db.insert('favorite_list_items', {
      'list_id': listId,
      'surah_number': surahNumber,
      'ayah_number': ayahNumber,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<int> removeFavoriteListItem(int id) async {
    final db = await database;
    return db.delete('favorite_list_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> getCollections() async {
    final db = await database;
    return db.query('verse_collections', orderBy: 'updated_at DESC');
  }

  Future<List<Map<String, Object?>>> getCollectionItems(int collectionId) async {
    final db = await database;
    return db.query('collection_verses', where: 'collection_id = ?', whereArgs: [collectionId], orderBy: 'added_at DESC');
  }

  Future<int> removeCollection(int id) async {
    final db = await database;
    return db.delete('verse_collections', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> removeCollectionVerse(int id) async {
    final db = await database;
    return db.delete('collection_verses', where: 'id = ?', whereArgs: [id]);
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
