import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MushafEdition {
  const MushafEdition(this.id, this.name, this.fontPattern);
  final int id;
  final String name, fontPattern;
  bool get isWarsh => id == 4;
}

// أسماء الطبعات حسب ما أفاد به صاحب التطبيق؛ تُراجع قبل النشر.
const List<MushafEdition> mushafEditions = [
  MushafEdition(3, 'المدينة — حفص 1405هـ', r'QCF_P(\d{3})\.(woff|ttf)),
];

/// رمز واحد في سطر من صفحة المصحف.
class MushafGlyph {
  const MushafGlyph(this.code, this.type, this.sura, this.aya, this.line, this.order);
  final String code;
  final int type, sura, aya, line, order;
}

/// مصحف المدينة بخطوط الصفحات (QCF2): تنزيل مرة واحدة ثم قراءة دون إنترنت.
class MushafStore {
  MushafStore._();

  static const int pageCount = 604;
  /// وصف مرحلة التنزيل الحالية لعرضه للمستخدم.
  static final ValueNotifier<String> status = ValueNotifier<String>('');

  static MushafEdition current = mushafEditions.first;

  static final Map<int, Map<int, List<MushafGlyph>>> _pages = {};
  static final Map<int, Map<int, int>> _maps = {};
  static final Map<String, Future<void>> _fonts = {};
  static final Map<int, Future<void>> _running = {};

  static Future<void> restoreSelection() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('mushaf_id');
    current = mushafEditions.firstWhere((e) => e.id == id, orElse: () => mushafEditions.first);
  }

  static Future<void> select(MushafEdition edition) async {
    current = edition;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mushaf_id', edition.id);
  }

  static Future<Directory> _root() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/qurani_library');
  }

  static Future<Directory> _directory([int? id]) async =>
      Directory('${(await _root()).path}/mushaf_${id ?? current.id}');

  static Future<bool> isReady([int? id]) async =>
      File('${(await _directory(id)).path}/.complete').exists();

  static Future<int> completedPages() async => await isReady() ? pageCount : 0;

  static Future<int> totalSizeBytes([int? id]) async {
    final dir = await _directory(id);
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }

  static Future<void> clearEdition([int? id]) async {
    final targetId = id ?? current.id;
    final dir = await _directory(targetId);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
    _pages.remove(targetId);
    _maps.remove(targetId);
    _fonts.removeWhere((key, _) => key.startsWith('mushaf_${targetId}_'));
  }

  static String fontFamily(int id, String name) => 'mushaf_${id}_$name';

  /// name: رقم الصفحة أو 'bsml'.
  static Future<void> loadFont(int id, String name) =>
      _fonts.putIfAbsent(fontFamily(id, name), () async {
        final file = File('${(await _directory(id)).path}/$name.ttf');
        if (!await file.exists()) return;
        final bytes = await file.readAsBytes();
        final loader = FontLoader(fontFamily(id, name))
          ..addFont(Future.value(ByteData.sublistView(bytes)));
        await loader.load();
      });

  static Future<bool> hasBsml(int id) async =>
      File('${(await _directory(id)).path}/bsml.ttf').exists();

  static Future<Map<int, List<MushafGlyph>>> _table(int id) async {
    final cached = _pages[id];
    if (cached != null) return cached;
    final path = '${(await _directory(id)).path}/glyphs.csv';
    return _pages[id] = await Isolate.run(() => _parseGlyphs(path));
  }

  static Future<List<MushafGlyph>> loadPage(int id, int page) async {
    final table = await _table(id);
    await loadFont(id, '$page');
    await loadFont(id, '1'); // البسملة في حفص تُرسم من خط الصفحة الأولى
    await loadFont(id, 'bsml');
    return table[page] ?? const [];
  }

  /// رموز كلمات البسملة من الآية الأولى في الفاتحة (لمصاحف حفص).
  static Future<List<String>> basmala(int id) async => [
        for (final g in (await _table(id))[1] ?? const <MushafGlyph>[])
          if (g.sura == 1 && g.aya == 1 && g.type == 1) g.code,
      ];

  /// رقم الآية المقابل بترقيم حفص، لفتح التفسير.
  static Future<int?> hafsAya(int id, int sura, int aya) async {
    if (id != 4) return aya;
    var map = _maps[id];
    if (map == null) {
      final file = File('${(await _directory(id)).path}/map.csv');
      map = <int, int>{};
      for (final line in await file.readAsLines()) {
        final c = line.split(',').map((v) => int.tryParse(v.trim()) ?? 0).toList();
        if (c.length >= 7) map[c[3] * 1000 + c[4]] = c[5];
      }
      _maps[id] = map;
    }
    return map[sura * 1000 + aya];
  }

  /// التقدّم من 0 إلى 1. استدعاء ثانٍ أثناء التنزيل ينتظر الأول.
  static Future<void> download({void Function(double)? onProgress}) {
    final edition = current;
    return _running[edition.id] ??=
        _download(edition, onProgress).whenComplete(() => _running.remove(edition.id));
  }

  static Future<void> _download(
      MushafEdition edition, void Function(double)? onProgress) async {
    if (await isReady(edition.id)) return;
    final root = await _root();
    final dir = await _directory(edition.id);
    await dir.create(recursive: true);
    final zip = File('${root.path}/mushaf_${edition.id}.zip.part');

    status.value = 'جارٍ الاتصال بالخادم…';
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final have = await zip.exists() ? await zip.length() : 0;
      final request = await client.getUrl(Uri.parse('https://wahy.net/wahyapp/api/downloadMushafData/${edition.id}'));
      request.headers.set('User-Agent', 'Qurani Android App');
      if (have > 0) request.headers.set('Range', 'bytes=$have-');
      final response = await request.close().timeout(const Duration(seconds: 45));
      if (response.statusCode == 416) {
        await zip.delete();
        throw const HttpException('أعد المحاولة لبدء التنزيل من جديد');
      }
      if (response.statusCode != 200 && response.statusCode != 206) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final resumed = response.statusCode == 206;
      var received = resumed ? have : 0;
      final total = response.contentLength > 0 ? received + response.contentLength : 0;
      final sink = zip.openWrite(mode: resumed ? FileMode.append : FileMode.write);
      try {
        await sink.addStream(response.timeout(const Duration(seconds: 45)).map((chunk) {
          received += chunk.length;
          final mb = (received / 1048576).toStringAsFixed(1);
          final all = total > 0 ? ' من ${(total / 1048576).toStringAsFixed(1)}' : '';
          status.value = 'تم تنزيل $mb$all م.ب';
          if (total > 0) onProgress?.call(received / total * 0.9);
          return chunk;
        }));
      } finally {
        await sink.close();
      }
    } finally {
      client.close();
    }

    status.value = 'جارٍ فك الملف وتجهيز الخطوط… قد يستغرق دقائق';
    final zipPath = zip.path;
    final outPath = dir.path;
    final pattern = edition.fontPattern;
    final id = edition.id;
    try {
      await Isolate.run(() => _extract(zipPath, outPath, pattern, id));
    } catch (_) {
      if (await zip.exists()) await zip.delete();
      rethrow;
    }
    await File('$outPath/.complete').writeAsString('ok', flush: true);
    await zip.delete();
    // حذف صفحات المصحف القديم (SVG) لتوفير المساحة.
    final old = Directory('${root.path}/mushaf_svg');
    if (await old.exists()) await old.delete(recursive: true);
    status.value = 'اكتمل التنزيل';
    onProgress?.call(1);
  }
}

Future<void> _extract(String zipPath, String outPath, String pattern, int id) async {
  final input = InputFileStream(zipPath);
  final fontName = RegExp(pattern, caseSensitive: false);
  final pages = <int>{};
  var hasTable = false;
  try {
    for (final file in ZipDecoder().decodeStream(input)) {
      if (!file.isFile || file.name.contains('__MACOSX')) continue;
      final base = file.name.split('/').last;
      final match = fontName.firstMatch(base);
      if (base.toLowerCase() == 'tb_glyph.csv') {
        File('$outPath/glyphs.csv').writeAsBytesSync(file.readBytes()!);
        hasTable = true;
      } else if (base.toLowerCase() == 'tb_warsh_hafs_map.csv') {
        File('$outPath/map.csv').writeAsBytesSync(file.readBytes()!);
      } else if (RegExp(r'BSML\.(woff|ttf)$', caseSensitive: false).hasMatch(base)) {
        File('$outPath/bsml.ttf').writeAsBytesSync(_toSfnt(file.readBytes()!));
      } else if (match != null) {
        final page = int.parse(match.group(1)!);
        if (page < 1 || page > 604) continue;
        File('$outPath/$page.ttf').writeAsBytesSync(_toSfnt(file.readBytes()!));
        pages.add(page);
      }
    }
  } finally {
    await input.close();
  }
  final extrasOk = id == 1 ||
      (File('$outPath/bsml.ttf').existsSync() &&
          (id != 4 || File('$outPath/map.csv').existsSync()));
  if (!hasTable || !extrasOk || pages.length != 604) {
    throw FormatException('ملف المصحف ناقص: ${pages.length} من 604 خطًا، الجدول: $hasTable');
  }
}

/// يحوّل WOFF 1 إلى TTF لأن Flutter لا يحمّل WOFF.
Uint8List _toSfnt(Uint8List woff) {
  final data = ByteData.sublistView(woff);
  if (data.getUint32(0) != 0x774F4646) return woff; // ليس WOFF
  final count = data.getUint16(12);
  final tables = <Uint8List>[];
  for (var i = 0; i < count; i++) {
    final entry = 44 + i * 20;
    final offset = data.getUint32(entry + 4);
    final packed = data.getUint32(entry + 8);
    final size = data.getUint32(entry + 12);
    final raw = woff.sublist(offset, offset + packed);
    tables.add(packed < size ? Uint8List.fromList(zlib.decode(raw)) : raw);
  }
  final header = 12 + count * 16;
  final length = tables.fold<int>(header, (sum, t) => sum + ((t.length + 3) & ~3));
  final out = Uint8List(length);
  final view = ByteData.sublistView(out);
  var power = 1, log = 0;
  while (power * 2 <= count) {
    power *= 2;
    log++;
  }
  view.setUint32(0, data.getUint32(4));
  view.setUint16(4, count);
  view.setUint16(6, power * 16);
  view.setUint16(8, log);
  view.setUint16(10, count * 16 - power * 16);
  var position = header;
  for (var i = 0; i < count; i++) {
    final entry = 44 + i * 20;
    final record = 12 + i * 16;
    view.setUint32(record, data.getUint32(entry));
    view.setUint32(record + 4, data.getUint32(entry + 16));
    view.setUint32(record + 8, position);
    view.setUint32(record + 12, tables[i].length);
    out.setAll(position, tables[i]);
    position += (tables[i].length + 3) & ~3;
  }
  return out;
}

Map<int, List<MushafGlyph>> _parseGlyphs(String path) {
  final pages = <int, List<MushafGlyph>>{};
  for (final line in const LineSplitter().convert(File(path).readAsStringSync())) {
    final c = line.replaceAll('"', '').split(',');
    if (c.length < 11) continue;
    int n(int i) => int.tryParse(c[i]) ?? 0;
    final page = n(8);
    if (page < 1) continue;
    (pages[page] ??= []).add(MushafGlyph(c[2], n(3), n(6), n(7), n(9), n(10)));
  }
  for (final list in pages.values) {
    list.sort((a, b) => a.line != b.line ? a.line - b.line : a.order - b.order);
  }
  return pages;
}
),
];

/// رمز واحد في سطر من صفحة المصحف.
class MushafGlyph {
  const MushafGlyph(this.code, this.type, this.sura, this.aya, this.line, this.order);
  final String code;
  final int type, sura, aya, line, order;
}

/// مصحف المدينة بخطوط الصفحات (QCF2): تنزيل مرة واحدة ثم قراءة دون إنترنت.
class MushafStore {
  MushafStore._();

  static const int pageCount = 604;
  /// وصف مرحلة التنزيل الحالية لعرضه للمستخدم.
  static final ValueNotifier<String> status = ValueNotifier<String>('');

  static MushafEdition current = mushafEditions.first;

  static final Map<int, Map<int, List<MushafGlyph>>> _pages = {};
  static final Map<int, Map<int, int>> _maps = {};
  static final Map<String, Future<void>> _fonts = {};
  static final Map<int, Future<void>> _running = {};

  static Future<void> restoreSelection() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('mushaf_id');
    current = mushafEditions.firstWhere((e) => e.id == id, orElse: () => mushafEditions.first);
  }

  static Future<void> select(MushafEdition edition) async {
    current = edition;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mushaf_id', edition.id);
  }

  static Future<Directory> _root() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/qurani_library');
  }

  static Future<Directory> _directory([int? id]) async =>
      Directory('${(await _root()).path}/mushaf_${id ?? current.id}');

  static Future<bool> isReady([int? id]) async =>
      File('${(await _directory(id)).path}/.complete').exists();

  static Future<int> completedPages() async => await isReady() ? pageCount : 0;

  static Future<int> totalSizeBytes([int? id]) async {
    final dir = await _directory(id);
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }

  static Future<void> clearEdition([int? id]) async {
    final targetId = id ?? current.id;
    final dir = await _directory(targetId);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
    _pages.remove(targetId);
    _maps.remove(targetId);
    _fonts.removeWhere((key, _) => key.startsWith('mushaf_${targetId}_'));
  }

  static String fontFamily(int id, String name) => 'mushaf_${id}_$name';

  /// name: رقم الصفحة أو 'bsml'.
  static Future<void> loadFont(int id, String name) =>
      _fonts.putIfAbsent(fontFamily(id, name), () async {
        final file = File('${(await _directory(id)).path}/$name.ttf');
        if (!await file.exists()) return;
        final bytes = await file.readAsBytes();
        final loader = FontLoader(fontFamily(id, name))
          ..addFont(Future.value(ByteData.sublistView(bytes)));
        await loader.load();
      });

  static Future<bool> hasBsml(int id) async =>
      File('${(await _directory(id)).path}/bsml.ttf').exists();

  static Future<Map<int, List<MushafGlyph>>> _table(int id) async {
    final cached = _pages[id];
    if (cached != null) return cached;
    final path = '${(await _directory(id)).path}/glyphs.csv';
    return _pages[id] = await Isolate.run(() => _parseGlyphs(path));
  }

  static Future<List<MushafGlyph>> loadPage(int id, int page) async {
    final table = await _table(id);
    await loadFont(id, '$page');
    await loadFont(id, '1'); // البسملة في حفص تُرسم من خط الصفحة الأولى
    await loadFont(id, 'bsml');
    return table[page] ?? const [];
  }

  /// رموز كلمات البسملة من الآية الأولى في الفاتحة (لمصاحف حفص).
  static Future<List<String>> basmala(int id) async => [
        for (final g in (await _table(id))[1] ?? const <MushafGlyph>[])
          if (g.sura == 1 && g.aya == 1 && g.type == 1) g.code,
      ];

  /// رقم الآية المقابل بترقيم حفص، لفتح التفسير.
  static Future<int?> hafsAya(int id, int sura, int aya) async {
    if (id != 4) return aya;
    var map = _maps[id];
    if (map == null) {
      final file = File('${(await _directory(id)).path}/map.csv');
      map = <int, int>{};
      for (final line in await file.readAsLines()) {
        final c = line.split(',').map((v) => int.tryParse(v.trim()) ?? 0).toList();
        if (c.length >= 7) map[c[3] * 1000 + c[4]] = c[5];
      }
      _maps[id] = map;
    }
    return map[sura * 1000 + aya];
  }

  /// التقدّم من 0 إلى 1. استدعاء ثانٍ أثناء التنزيل ينتظر الأول.
  static Future<void> download({void Function(double)? onProgress}) {
    final edition = current;
    return _running[edition.id] ??=
        _download(edition, onProgress).whenComplete(() => _running.remove(edition.id));
  }

  static Future<void> _download(
      MushafEdition edition, void Function(double)? onProgress) async {
    if (await isReady(edition.id)) return;
    final root = await _root();
    final dir = await _directory(edition.id);
    await dir.create(recursive: true);
    final zip = File('${root.path}/mushaf_${edition.id}.zip.part');

    status.value = 'جارٍ الاتصال بالخادم…';
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final have = await zip.exists() ? await zip.length() : 0;
      final request = await client.getUrl(Uri.parse('https://wahy.net/wahyapp/api/downloadMushafData/${edition.id}'));
      request.headers.set('User-Agent', 'Qurani Android App');
      if (have > 0) request.headers.set('Range', 'bytes=$have-');
      final response = await request.close().timeout(const Duration(seconds: 45));
      if (response.statusCode == 416) {
        await zip.delete();
        throw const HttpException('أعد المحاولة لبدء التنزيل من جديد');
      }
      if (response.statusCode != 200 && response.statusCode != 206) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final resumed = response.statusCode == 206;
      var received = resumed ? have : 0;
      final total = response.contentLength > 0 ? received + response.contentLength : 0;
      final sink = zip.openWrite(mode: resumed ? FileMode.append : FileMode.write);
      try {
        await sink.addStream(response.timeout(const Duration(seconds: 45)).map((chunk) {
          received += chunk.length;
          final mb = (received / 1048576).toStringAsFixed(1);
          final all = total > 0 ? ' من ${(total / 1048576).toStringAsFixed(1)}' : '';
          status.value = 'تم تنزيل $mb$all م.ب';
          if (total > 0) onProgress?.call(received / total * 0.9);
          return chunk;
        }));
      } finally {
        await sink.close();
      }
    } finally {
      client.close();
    }

    status.value = 'جارٍ فك الملف وتجهيز الخطوط… قد يستغرق دقائق';
    final zipPath = zip.path;
    final outPath = dir.path;
    final pattern = edition.fontPattern;
    final id = edition.id;
    try {
      await Isolate.run(() => _extract(zipPath, outPath, pattern, id));
    } catch (_) {
      if (await zip.exists()) await zip.delete();
      rethrow;
    }
    await File('$outPath/.complete').writeAsString('ok', flush: true);
    await zip.delete();
    // حذف صفحات المصحف القديم (SVG) لتوفير المساحة.
    final old = Directory('${root.path}/mushaf_svg');
    if (await old.exists()) await old.delete(recursive: true);
    status.value = 'اكتمل التنزيل';
    onProgress?.call(1);
  }
}

Future<void> _extract(String zipPath, String outPath, String pattern, int id) async {
  final input = InputFileStream(zipPath);
  final fontName = RegExp(pattern, caseSensitive: false);
  final pages = <int>{};
  var hasTable = false;
  try {
    for (final file in ZipDecoder().decodeStream(input)) {
      if (!file.isFile || file.name.contains('__MACOSX')) continue;
      final base = file.name.split('/').last;
      final match = fontName.firstMatch(base);
      if (base.toLowerCase() == 'tb_glyph.csv') {
        File('$outPath/glyphs.csv').writeAsBytesSync(file.readBytes()!);
        hasTable = true;
      } else if (base.toLowerCase() == 'tb_warsh_hafs_map.csv') {
        File('$outPath/map.csv').writeAsBytesSync(file.readBytes()!);
      } else if (RegExp(r'BSML\.(woff|ttf)$', caseSensitive: false).hasMatch(base)) {
        File('$outPath/bsml.ttf').writeAsBytesSync(_toSfnt(file.readBytes()!));
      } else if (match != null) {
        final page = int.parse(match.group(1)!);
        if (page < 1 || page > 604) continue;
        File('$outPath/$page.ttf').writeAsBytesSync(_toSfnt(file.readBytes()!));
        pages.add(page);
      }
    }
  } finally {
    await input.close();
  }
  final extrasOk = id == 1 ||
      (File('$outPath/bsml.ttf').existsSync() &&
          (id != 4 || File('$outPath/map.csv').existsSync()));
  if (!hasTable || !extrasOk || pages.length != 604) {
    throw FormatException('ملف المصحف ناقص: ${pages.length} من 604 خطًا، الجدول: $hasTable');
  }
}

/// يحوّل WOFF 1 إلى TTF لأن Flutter لا يحمّل WOFF.
Uint8List _toSfnt(Uint8List woff) {
  final data = ByteData.sublistView(woff);
  if (data.getUint32(0) != 0x774F4646) return woff; // ليس WOFF
  final count = data.getUint16(12);
  final tables = <Uint8List>[];
  for (var i = 0; i < count; i++) {
    final entry = 44 + i * 20;
    final offset = data.getUint32(entry + 4);
    final packed = data.getUint32(entry + 8);
    final size = data.getUint32(entry + 12);
    final raw = woff.sublist(offset, offset + packed);
    tables.add(packed < size ? Uint8List.fromList(zlib.decode(raw)) : raw);
  }
  final header = 12 + count * 16;
  final length = tables.fold<int>(header, (sum, t) => sum + ((t.length + 3) & ~3));
  final out = Uint8List(length);
  final view = ByteData.sublistView(out);
  var power = 1, log = 0;
  while (power * 2 <= count) {
    power *= 2;
    log++;
  }
  view.setUint32(0, data.getUint32(4));
  view.setUint16(4, count);
  view.setUint16(6, power * 16);
  view.setUint16(8, log);
  view.setUint16(10, count * 16 - power * 16);
  var position = header;
  for (var i = 0; i < count; i++) {
    final entry = 44 + i * 20;
    final record = 12 + i * 16;
    view.setUint32(record, data.getUint32(entry));
    view.setUint32(record + 4, data.getUint32(entry + 16));
    view.setUint32(record + 8, position);
    view.setUint32(record + 12, tables[i].length);
    out.setAll(position, tables[i]);
    position += (tables[i].length + 3) & ~3;
  }
  return out;
}

Map<int, List<MushafGlyph>> _parseGlyphs(String path) {
  final pages = <int, List<MushafGlyph>>{};
  for (final line in const LineSplitter().convert(File(path).readAsStringSync())) {
    final c = line.replaceAll('"', '').split(',');
    if (c.length < 11) continue;
    int n(int i) => int.tryParse(c[i]) ?? 0;
    final page = n(8);
    if (page < 1) continue;
    (pages[page] ??= []).add(MushafGlyph(c[2], n(3), n(6), n(7), n(9), n(10)));
  }
  for (final list in pages.values) {
    list.sort((a, b) => a.line != b.line ? a.line - b.line : a.order - b.order);
  }
  return pages;
}
