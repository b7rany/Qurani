/// مصدر نص المصحف. لا يُعرض نص حتى يوفّر التطبيق مصدراً موثقاً.
class AyahRecord {
  const AyahRecord({required this.sura, required this.aya, required this.text, this.lineStart = 1, this.lineEnd = 1});
  final int sura;
  final int aya;
  final String text;
  final int lineStart;
  final int lineEnd;
}

abstract class QuranSource {
  Future<List<AyahRecord>> loadPage({
    required String riwayah,
    required String edition,
    required int page,
  });
}

class QuranSourceUnavailable implements Exception {
  const QuranSourceUnavailable();
  @override
  String toString() => 'Quran source is not configured';
}

class UnconfiguredQuranSource extends QuranSource {
  @override
  Future<List<AyahRecord>> loadPage({
    required String riwayah,
    required String edition,
    required int page,
  }) async {
    throw const QuranSourceUnavailable();
  }
}
