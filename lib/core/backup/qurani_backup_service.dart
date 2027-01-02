import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Export and restore Qurani's user-owned local preferences without touching
/// bundled Quran content, downloaded Mushaf pages, or application identity.
class QuraniBackupService {
  static const int schemaVersion = 1;
  static const String _format = 'qurani-user-data';
  static const Set<String> _exactKeys = {
    'home_section_layout',
  };
  static const List<String> _prefixes = [
    'reading.',
    'settings.',
    'favorites.',
    'ayah_groups.',
    'ayah-groups.',
  ];

  const QuraniBackupService();

  bool _isUserDataKey(String key) =>
      _exactKeys.contains(key) || _prefixes.any(key.startsWith);

  Map<String, Object?> _readPayload(SharedPreferences prefs) {
    final payload = <String, Object?>{};
    for (final key in prefs.getKeys().where(_isUserDataKey).toList()..sort()) {
      final value = prefs.get(key);
      if (value is String || value is bool || value is int || value is double) {
        payload[key] = value;
      } else if (value is List<String>) {
        payload[key] = value;
      }
    }
    return payload;
  }

  String _digest(Map<String, Object?> payload) =>
      sha256.convert(utf8.encode(jsonEncode(payload))).toString();

  Future<File> exportToFile({String? destinationPath}) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = _readPayload(prefs);
    final document = <String, Object?>{
      'format': _format,
      'schemaVersion': schemaVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'checksum': _digest(payload),
      'data': payload,
    };
    final path = destinationPath ??
        '${(await getApplicationDocumentsDirectory()).path}/qurani-backup-${DateTime.now().toUtc().millisecondsSinceEpoch}.json';
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(document), flush: true);
    return file;
  }

  Future<int> restoreFromFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw const FormatException('ملف النسخة الاحتياطية غير موجود.');
    }
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != _format ||
        decoded['schemaVersion'] != schemaVersion ||
        decoded['data'] is! Map<String, dynamic> ||
        decoded['checksum'] is! String) {
      throw const FormatException('صيغة النسخة الاحتياطية أو إصدارها غير مدعوم.');
    }

    final raw = decoded['data'] as Map<String, dynamic>;
    final payload = <String, Object?>{};
    for (final entry in raw.entries) {
      final value = entry.value;
      if (!_isUserDataKey(entry.key) ||
          !(value is String || value is bool || value is int || value is double ||
              (value is List && value.every((item) => item is String)))) {
        throw const FormatException('تحتوي النسخة على بيانات غير صالحة.');
      }
      payload[entry.key] = value is List ? List<String>.from(value as List) : value;
    }
    if (_digest(payload) != decoded['checksum']) {
      throw const FormatException('فشل التحقق من سلامة النسخة الاحتياطية.');
    }

    final prefs = await SharedPreferences.getInstance();
    final previous = _readPayload(prefs);
    final previousKeys = prefs.getKeys().where(_isUserDataKey).toSet();
    try {
      for (final key in previousKeys) {
        await prefs.remove(key);
      }
      for (final entry in payload.entries) {
        final value = entry.value;
        var saved = false;
        if (value is String) saved = await prefs.setString(entry.key, value);
        if (value is bool) saved = await prefs.setBool(entry.key, value);
        if (value is int) saved = await prefs.setInt(entry.key, value);
        if (value is double) saved = await prefs.setDouble(entry.key, value);
        if (value is List<String>) saved = await prefs.setStringList(entry.key, value);
        if (!saved) throw StateError('تعذر حفظ المفتاح ${entry.key}');
      }
    } catch (_) {
      for (final key in prefs.getKeys().where(_isUserDataKey).toList()) {
        await prefs.remove(key);
      }
      for (final entry in previous.entries) {
        final value = entry.value;
        if (value is String) await prefs.setString(entry.key, value);
        if (value is bool) await prefs.setBool(entry.key, value);
        if (value is int) await prefs.setInt(entry.key, value);
        if (value is double) await prefs.setDouble(entry.key, value);
        if (value is List<String>) await prefs.setStringList(entry.key, value);
      }
      rethrow;
    }
    return payload.length;
  }
}
