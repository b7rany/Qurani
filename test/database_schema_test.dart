import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/core/database/database_schema.dart';

void main() {
  group('QuraniDatabaseSchema', () {
    test('has a positive schema version and stable database filename', () {
      expect(QuraniDatabaseSchema.version, greaterThan(0));
      expect(QuraniDatabaseSchema.fileName, 'qurani.db');
    });

    test('creates all personal-data tables without embedding Quran content', () {
      final sql = QuraniDatabaseSchema.createStatements.join('\n').toLowerCase();

      expect(sql, contains('reading_position'));
      expect(sql, contains('bookmarks'));
      expect(sql, contains('favorites'));
      expect(sql, contains('verse_collections'));
      expect(sql, contains('collection_verses'));
      expect(sql, contains('memorization_progress'));
      expect(sql, contains('personal_stats'));
      expect(sql, contains('on delete cascade'));
      expect(sql, isNot(contains('insert into')));
    });

    test('enforces known Quran surah and Mushaf page bounds', () {
      final sql = QuraniDatabaseSchema.createStatements.join('\n');
      expect(sql, contains('BETWEEN 1 AND 114'));
      expect(sql, contains('BETWEEN 1 AND 604'));
    });
  });
}
