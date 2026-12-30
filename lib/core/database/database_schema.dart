/// SQLite schema for user-owned Qurani data.
///
/// Qur'an text and tafsir content are intentionally kept out of this schema
/// until verified source datasets and licensing are established.
abstract final class QuraniDatabaseSchema {
  static const version = 2;
  static const fileName = 'qurani.db';

  static const createStatements = <String>[
    '''
    CREATE TABLE reading_position (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      surah_number INTEGER NOT NULL CHECK (surah_number BETWEEN 1 AND 114),
      ayah_number INTEGER NOT NULL CHECK (ayah_number >= 1),
      page_number INTEGER CHECK (page_number BETWEEN 1 AND 604),
      view_mode TEXT NOT NULL DEFAULT 'text'
        CHECK (view_mode IN ('text', 'mushaf')),
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE bookmarks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      surah_number INTEGER NOT NULL CHECK (surah_number BETWEEN 1 AND 114),
      ayah_number INTEGER NOT NULL CHECK (ayah_number >= 1),
      label TEXT,
      note TEXT,
      created_at TEXT NOT NULL,
      UNIQUE (surah_number, ayah_number)
    )
    ''',
    '''
    CREATE TABLE favorites (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      surah_number INTEGER NOT NULL CHECK (surah_number BETWEEN 1 AND 114),
      ayah_number INTEGER NOT NULL CHECK (ayah_number >= 1),
      created_at TEXT NOT NULL,
      UNIQUE (surah_number, ayah_number)
    )
    ''',
    '''
    CREATE TABLE favorite_lists (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      created_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE favorite_list_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      list_id INTEGER NOT NULL,
      surah_number INTEGER NOT NULL CHECK (surah_number BETWEEN 1 AND 114),
      ayah_number INTEGER NOT NULL CHECK (ayah_number >= 1),
      created_at TEXT NOT NULL,
      UNIQUE (list_id, surah_number, ayah_number),
      FOREIGN KEY (list_id) REFERENCES favorite_lists(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE verse_collections (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE collection_verses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      collection_id INTEGER NOT NULL,
      surah_number INTEGER NOT NULL CHECK (surah_number BETWEEN 1 AND 114),
      ayah_number INTEGER NOT NULL CHECK (ayah_number >= 1),
      added_at TEXT NOT NULL,
      UNIQUE (collection_id, surah_number, ayah_number),
      FOREIGN KEY (collection_id) REFERENCES verse_collections(id)
        ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE memorization_progress (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      surah_number INTEGER NOT NULL CHECK (surah_number BETWEEN 1 AND 114),
      ayah_number INTEGER NOT NULL CHECK (ayah_number >= 1),
      status TEXT NOT NULL CHECK (status IN ('memorized', 'reviewing', 'learning')),
      last_reviewed_at TEXT,
      updated_at TEXT NOT NULL,
      UNIQUE (surah_number, ayah_number)
    )
    ''',
    '''
    CREATE TABLE personal_stats (
      stat_key TEXT PRIMARY KEY,
      stat_value TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    'CREATE INDEX idx_bookmarks_surah ON bookmarks(surah_number, ayah_number)',
    'CREATE INDEX idx_favorites_surah ON favorites(surah_number, ayah_number)',
    'CREATE INDEX idx_favorite_list_items_list ON favorite_list_items(list_id)',
    'CREATE INDEX idx_collection_verses_collection ON collection_verses(collection_id)',
    'CREATE INDEX idx_memorization_status ON memorization_progress(status)',
  ];
}
