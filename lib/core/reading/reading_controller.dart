import 'dart:convert';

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

class ReadingNote {
  const ReadingNote({
    required this.id,
    required this.sura,
    required this.aya,
    required this.text,
    this.page,
    required this.createdAtIso,
  });

  final String id;
  final int sura;
  final int aya;
  final int? page;
  final String text;
  final String createdAtIso;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sura': sura,
        'aya': aya,
        if (page != null) 'page': page,
        'text': text,
        'createdAt': createdAtIso,
      };

  static ReadingNote? fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final sura = int.tryParse(json['sura']?.toString() ?? '');
    final aya = int.tryParse(json['aya']?.toString() ?? '');
    final page = int.tryParse(json['page']?.toString() ?? '');
    final text = json['text']?.toString().trim() ?? '';
    final createdAt = json['createdAt']?.toString() ?? '';
    if (id == null || id.isEmpty || sura == null || aya == null || text.isEmpty) {
      return null;
    }
    return ReadingNote(
      id: id,
      sura: sura.clamp(1, 114),
      aya: aya < 1 ? 1 : aya,
      page: page,
      text: text,
      createdAtIso: createdAt,
    );
  }
}

class ReadingController extends ChangeNotifier {
  ReadingController({QuranSource? source}) : source = source ?? KfgqpcQuranSource();

  final QuranSource source;
  ReadingPosition? _lastPosition;
  final List<ReadingBookmark> _bookmarks = [];
  final Set<ReadingBookmark> _memorized = {};
  final List<ReadingNote> _notes = [];
  int _completedKhatmahs = 0;
  int _dailyPagesGoal = 20;

  ReadingPosition? get lastPosition => _lastPosition;
  List<ReadingBookmark> get bookmarks => List.unmodifiable(_bookmarks);
  List<ReadingBookmark> get memorized => List.unmodifiable(_memorized);
  List<ReadingNote> get notes => List.unmodifiable(_notes);
  int get completedKhatmahs => _completedKhatmahs;
  int get dailyPagesGoal => _dailyPagesGoal;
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
    controller._completedKhatmahs = (prefs.getInt('reading.khatmahs') ?? 0).clamp(0, 9999);
    controller._dailyPagesGoal = (prefs.getInt('reading.dailyGoal') ?? 20).clamp(1, 604);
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
    final encodedNotes = prefs.getStringList('reading.notes') ?? const [];
    for (final raw in encodedNotes) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final note = ReadingNote.fromJson(decoded);
          if (note != null) controller._notes.add(note);
        }
      } catch (_) {}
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

  void setDailyPagesGoal(int pages) {
    final clamped = pages.clamp(1, 604);
    if (_dailyPagesGoal == clamped) return;
    _dailyPagesGoal = clamped;
    notifyListeners();
    _persist();
  }

  void incrementKhatmah() {
    _completedKhatmahs++;
    notifyListeners();
    _persist();
  }

  void addNote({
    required int sura,
    required int aya,
    int? page,
    required String text,
  }) {
    final trimmed = text.trim();
    if (sura < 1 || sura > 114 || aya < 1 || trimmed.isEmpty) return;
    final note = ReadingNote(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      sura: sura,
      aya: aya,
      page: page,
      text: trimmed,
      createdAtIso: DateTime.now().toIso8601String(),
    );
    _notes.insert(0, note);
    notifyListeners();
    _persist();
  }

  void removeNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
    _persist();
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
    await prefs.setInt('reading.khatmahs', _completedKhatmahs);
    await prefs.setInt('reading.dailyGoal', _dailyPagesGoal);
    await prefs.setStringList('reading.bookmarks', _bookmarks
        .map((b) => '${b.sura}:${b.aya}:${b.page ?? ''}').toList());
    await prefs.setStringList('reading.memorized', _memorized
        .map((b) => '${b.sura}:${b.aya}:${b.page ?? ''}').toList());
    await prefs.setStringList('reading.notes', _notes
        .map((n) => jsonEncode(n.toJson())).toList());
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
