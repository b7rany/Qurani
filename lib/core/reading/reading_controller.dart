import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../quran/quran_source.dart';
import '../quran/kfgqpc_quran_source.dart';

class ReadingPosition {
  const ReadingPosition({required this.sura, required this.aya, this.page});
  final int sura;
  final int aya;
  final int? page;
}

class ReadingBookmark {
  const ReadingBookmark({required this.sura, required this.aya, this.page});
  final int sura;
  final int aya;
  final int? page;

  @override
  bool operator ==(Object other) => other is ReadingBookmark &&
      other.sura == sura && other.aya == aya;
  @override
  int get hashCode => Object.hash(sura, aya);
}

class ReadingController extends ChangeNotifier {
  ReadingController({QuranSource? source}) : source = source ?? KfgqpcQuranSource();

  final QuranSource source;
  ReadingPosition? _lastPosition;
  final List<ReadingBookmark> _bookmarks = [];
  final Set<ReadingBookmark> _memorized = {};

  ReadingPosition? get lastPosition => _lastPosition;
  List<ReadingBookmark> get bookmarks => List.unmodifiable(_bookmarks);
  List<ReadingBookmark> get memorized => List.unmodifiable(_memorized);
  bool isMemorized(int sura, int aya) => _memorized.contains(ReadingBookmark(sura: sura, aya: aya));

  static Future<ReadingController> load({QuranSource? source}) async {
    final controller = ReadingController(source: source);
    final prefs = await SharedPreferences.getInstance();
    final sura = prefs.getInt('reading.sura');
    final aya = prefs.getInt('reading.aya');
    final page = prefs.getInt('reading.page');
    if (sura != null && aya != null && sura >= 1 && sura <= 114 && aya >= 1) {
      controller._lastPosition = ReadingPosition(sura: sura, aya: aya, page: page);
    }
    final encoded = prefs.getStringList('reading.bookmarks') ?? const [];
    for (final item in encoded) {
      final parts = item.split(':');
      if (parts.length >= 2) {
        final s = int.tryParse(parts[0]);
        final a = int.tryParse(parts[1]);
        final p = parts.length > 2 ? int.tryParse(parts[2]) : null;
        if (s != null && a != null && s >= 1 && s <= 114 && a >= 1) {
          controller._bookmarks.add(ReadingBookmark(sura: s, aya: a, page: p));
        }
      }
    }
    final memorized = prefs.getStringList('reading.memorized') ?? const [];
    for (final item in memorized) {
      final parts = item.split(':');
      if (parts.length >= 2) {
        final s = int.tryParse(parts[0]);
        final a = int.tryParse(parts[1]);
        final p = parts.length > 2 ? int.tryParse(parts[2]) : null;
        if (s != null && a != null && s >= 1 && s <= 114 && a >= 1) {
          controller._memorized.add(ReadingBookmark(sura: s, aya: a, page: p));
        }
      }
    }
    return controller;
  }

  void setLastPosition(ReadingPosition position) {
    if (position.sura < 1 || position.sura > 114 || position.aya < 1) return;
    _lastPosition = position;
    notifyListeners();
    _persist();
  }

  bool isBookmarked(int sura, int aya) =>
      _bookmarks.contains(ReadingBookmark(sura: sura, aya: aya));

  void toggleBookmark(int sura, int aya, {int? page}) {
    if (sura < 1 || sura > 114 || aya < 1) return;
    final item = ReadingBookmark(sura: sura, aya: aya, page: page);
    if (!_bookmarks.remove(item)) _bookmarks.add(item);
    notifyListeners();
    _persist();
  }

  void toggleMemorized(int sura, int aya, {int? page}) {
    if (sura < 1 || sura > 114 || aya < 1) return;
    final item = ReadingBookmark(sura: sura, aya: aya, page: page);
    if (!_memorized.remove(item)) _memorized.add(item);
    notifyListeners();
    _persist();
  }

  void removeBookmark(ReadingBookmark bookmark) {
    _bookmarks.remove(bookmark);
    notifyListeners();
    _persist();
  }

  void removeMemorized(ReadingBookmark item) {
    if (_memorized.remove(item)) {
      notifyListeners();
      _persist();
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final pos = _lastPosition;
    if (pos != null) {
      await prefs.setInt('reading.sura', pos.sura);
      await prefs.setInt('reading.aya', pos.aya);
      if (pos.page != null) {
        await prefs.setInt('reading.page', pos.page!);
      } else {
        await prefs.remove('reading.page');
      }
    }
    await prefs.setStringList('reading.bookmarks', _bookmarks
        .map((b) => '${b.sura}:${b.aya}:${b.page ?? ''}').toList());
    await prefs.setStringList('reading.memorized', _memorized
        .map((b) => '${b.sura}:${b.aya}:${b.page ?? ''}').toList());
  }
}

class ReadingScope extends InheritedNotifier<ReadingController> {
  const ReadingScope({super.key, required ReadingController controller, required super.child})
      : super(notifier: controller);

  static ReadingController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ReadingScope>();
    assert(scope != null, 'ReadingScope not found');
    return scope!.notifier!;
  }
}
