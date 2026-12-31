import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/core/database/qurani_data_transfer.dart';

void main() {
  test('rejects a backup with an unsupported format version', () {
    final backup = jsonEncode({
      'format': 'qurani-personal-data',
      'formatVersion': 999,
      'data': <String, Object?>{},
    });

    expect(
      () => QuraniDataTransfer.importJson(backup),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects invalid verse references before touching the database', () {
    final backup = jsonEncode({
      'format': 'qurani-personal-data',
      'formatVersion': 1,
      'data': {
        'bookmarks': [
          {
            'id': 1,
            'surah_number': 115,
            'ayah_number': 1,
            'label': null,
            'note': null,
            'created_at': '2026-12-31T00:00:00Z',
          },
        ],
      },
    });

    expect(
      () => QuraniDataTransfer.importJson(backup),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects incomplete backups instead of silently clearing missing tables', () {
    final backup = jsonEncode({
      'format': 'qurani-personal-data',
      'formatVersion': 1,
      'data': {'bookmarks': <Object>[]},
    });

    expect(
      () => QuraniDataTransfer.importJson(backup),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects malformed table payloads before opening the database', () {
    final backup = jsonEncode({
      'format': 'qurani-personal-data',
      'formatVersion': 1,
      'data': {'favorites': 'not-a-list'},
    });

    expect(
      () => QuraniDataTransfer.importJson(backup),
      throwsA(isA<FormatException>()),
    );
  });
}
