import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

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
  static const String url = 'https://wahy.net/wahyapp/api/downloadMushafData/1';

  static Map<int, List<MushafGlyph>>? _pages;
  static final Map<int, Future<void>> _fonts = {};
  static Future<void>? _running;

  static Future<Directory> _root() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/qurani_library');
  }

  static Future<Directory> _directory() async =>
      Directory('${(await _root()).path}/mushaf_qcf2');

  static Future<bool> isReady() async =>
      File('${(await _directory()).path}/.complete').exists();

  static Future<int> completedPages() async => await isReady() ? pageCount : 0;

  static String fontFamily(int page) => 'qcf2_$page';

  static Future<void> loadFont(int page) => _fonts.putIfAbsent(page, () async {
        final dir = await _directory();
        final bytes = await File('${dir.path}/$page.ttf').readAsBytes();
        final loader = FontLoader(fontFamily(page))
          ..addFont(Future.value(ByteData.sublistView(bytes)));
        await loader.load();
      });

  static Future<List<MushafGlyph>> loadPage(int page) async {
    if (_pages == null) {
      final path = '${(await _directory()).path}/glyphs.csv';
      _pages = await Isolate.run(() => _parseGlyphs(path));
    }
    await loadFont(page);
    await loadFont(1); // البسملة تُرسم من خط الصفحة الأولى
    return _pages![page] ?? const [];
  }

  /// التقدّم من 0 إلى 1. استدعاء ثانٍ أثناء التنزيل ينتظر الأول.
  static Future<void> download({void Function(double)? onProgress}) =>
      _running ??= _download(onProgress).whenComplete(() => _running = null);

  static Future<void> _download(void Function(double)? onProgress) async {
    if (await isReady()) return;
    final root = await _root();
    final dir = await _directory();
    await dir.create(recursive: true);
    final zip = File('${root.path}/mushaf_qcf2.zip.part');

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final have = await zip.exists() ? await zip.length() : 0;
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set('User-Agent', 'Qurani Android App');
      if (have > 0) request.headers.set('Range', 'bytes=$have-');
      final response = await request.close();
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
          if (total > 0) onProgress?.call(received / total * 0.9);
          return chunk;
        }));
      } finally {
        await sink.close();
      }
    } finally {
      client.close();
    }

    final zipPath = zip.path;
    final outPath = dir.path;
    try {
      await Isolate.run(() => _extract(zipPath, outPath));
    } catch (_) {
      if (await zip.exists()) await zip.delete();
      rethrow;
    }
    await File('$outPath/.complete').writeAsString('ok', flush: true);
    await zip.delete();
    // حذف صفحات المصحف القديم (SVG) لتوفير المساحة.
    final old = Directory('${root.path}/mushaf_svg');
    if (await old.exists()) await old.delete(recursive: true);
    onProgress?.call(1);
  }
}

Future<void> _extract(String zipPath, String outPath) async {
  final input = InputFileStream(zipPath);
  final fontName = RegExp(r'QCF2(\d{3})\.(woff|ttf)$', caseSensitive: false);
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
  if (!hasTable || pages.length != 604) {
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
