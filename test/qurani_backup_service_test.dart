import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/core/backup/qurani_backup_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const service = QuraniBackupService();
  late Directory temp;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    temp = await Directory.systemTemp.createTemp('qurani-backup-test-');
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  test('exports and restores user data while preserving unrelated keys', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reading.sura', 18);
    await prefs.setInt('reading.aya', 10);
    await prefs.setStringList('reading.bookmarks', ['1:1:1', '2:3:2']);
    await prefs.setBool('settings.pageMode', false);
    await prefs.setString('unrelated.cache', 'keep-me');

    final backup = await service.exportToFile(
      destinationPath: '${temp.path}/backup.json',
    );

    await prefs.setInt('reading.sura', 99);
    await prefs.setStringList('reading.bookmarks', []);
    final restoredCount = await service.restoreFromFile(backup.path);

    expect(restoredCount, 4);
    expect(prefs.getInt('reading.sura'), 18);
    expect(prefs.getInt('reading.aya'), 10);
    expect(prefs.getStringList('reading.bookmarks'), ['1:1:1', '2:3:2']);
    expect(prefs.getBool('settings.pageMode'), isFalse);
    expect(prefs.getString('unrelated.cache'), 'keep-me');
  });

  test('rejects modified backup without changing current data', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reading.sura', 5);
    final backup = await service.exportToFile(
      destinationPath: '${temp.path}/backup.json',
    );
    final changed = (await backup.readAsString()).replaceFirst('"reading.sura": 5', '"reading.sura": 6');
    await backup.writeAsString(changed);

    expect(() => service.restoreFromFile(backup.path), throwsFormatException);
    expect(prefs.getInt('reading.sura'), 5);
  });

  test('rejects unsupported backup versions', () async {
    final file = File('${temp.path}/future.json');
    await file.writeAsString('{"format":"qurani-user-data","schemaVersion":999,"data":{},"checksum":"x"}');
    expect(() => service.restoreFromFile(file.path), throwsFormatException);
  });
}
