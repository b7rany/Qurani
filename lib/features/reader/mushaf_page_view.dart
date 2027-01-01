import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/quran/mushaf_image_store.dart';
import '../../core/quran/quran_source.dart';
import '../../core/reading/reading_controller.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../tafsir/tafsir_screen.dart';

/// Displays downloaded Madinah Mushaf pages and uses bundled Quran text for
/// any page that has not been downloaded yet.
class MushafPageView extends StatefulWidget {
  const MushafPageView({
    super.key,
    required this.page,
    required this.onPageChanged,
    required this.fallback,
  });

  final int page;
  final ValueChanged<int> onPageChanged;
  final Widget fallback;

  @override
  State<MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<MushafPageView> {
  late final PageController _controller;
  bool _busy = false;
  int _completed = 0;
  double _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.page - 1);
    _refresh();
  }

  @override
  void didUpdateWidget(covariant MushafPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page && _controller.hasClients) {
      final current = _controller.page?.round();
      if (current != widget.page - 1) {
        _controller.jumpToPage(widget.page - 1);
      }
    }
  }

  Future<void> _refresh() async {
    final count = await MushafImageStore.completedPages();
    if (!mounted) return;
    setState(() => _completed = count);
  }

  Future<void> _download() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await MushafImageStore.download(onProgress: (value) {
        if (mounted) setState(() => _progress = value);
      });
      await _refresh();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
      await _refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openAyahPicker(int page) async {
    final reading = ReadingScope.of(context);
    final settings = SettingsScope.of(context);
    final ayatFuture = reading.source.loadPage(
      riwayah: settings.riwayah,
      edition: settings.edition,
      page: page,
    );
    final selected = await showModalBottomSheet<AyahRecord>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.q.surface,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.72,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'آيات الصفحة $page',
                        style: TextStyle(
                          color: context.q.textStrong,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'إغلاق',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<AyahRecord>>(
                  future: ayatFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError || snapshot.data == null) {
                      return const Center(
                        child: Text('تعذر تحميل آيات هذه الصفحة. تحقق من تنزيل بيانات المصحف.'),
                      );
                    }
                    final ayat = snapshot.data!;
                    if (ayat.isEmpty) {
                      return const Center(child: Text('لا توجد آيات مسجلة لهذه الصفحة.'));
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 18),
                      itemCount: ayat.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final ayah = ayat[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: context.q.surfaceAlt,
                            child: Text(
                              ayah.aya.toString(),
                              style: TextStyle(
                                color: context.q.textStrong,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          title: Text('السورة ${ayah.sura} · الآية ${ayah.aya}'),
                          subtitle: Text(
                            ayah.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                          ),
                          onTap: () => Navigator.pop(sheetContext, ayah),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    reading.setLastPosition(
      ReadingPosition(sura: selected.sura, aya: selected.aya, page: page),
    );
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TafsirScreen(
        initialSurah: selected.sura,
        initialAyah: selected.aya,
      ),
    ));
  }

  Widget _ayahPickerButton(int page) {
    return Positioned(
      bottom: 18,
      right: 16,
      child: Material(
        color: context.q.accent,
        borderRadius: BorderRadius.circular(24),
        elevation: 3,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _openAyahPicker(page),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, color: Colors.white, size: 18),
                SizedBox(width: 7),
                Text('آيات الصفحة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _downloadCurrentPage(int page) async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      await MushafImageStore.downloadPage(page);
      await _refresh();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _pageContent(int page) {
    return FutureBuilder<bool>(
      future: MushafImageStore.hasPage(page),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data == true) {
          return FutureBuilder<File>(
            future: MushafImageStore.pageFile(page),
            builder: (context, fileSnapshot) {
              if (!fileSnapshot.hasData) return const Center(child: CircularProgressIndicator());
              return InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: SvgPicture.file(
                      fileSnapshot.data!,
                      fit: BoxFit.contain,
                      semanticsLabel: 'صفحة المصحف $page',
                      placeholderBuilder: (_) => const Center(child: CircularProgressIndicator()),
                    ),
                  ),
                ),
              );
            },
          );
        }
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.menu_book_rounded, size: 54),
                const SizedBox(height: 12),
                Text('صفحة المصحف $page غير منزّلة', style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('نزّل هذه الصفحة وحدها أو نزّل صفحات المصحف كاملة للعمل دون إنترنت.', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _busy ? null : () => _downloadCurrentPage(page),
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('تنزيل هذه الصفحة'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_completed < MushafImageStore.pageCount) _downloadBanner(context),
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: MushafImageStore.pageCount,
            onPageChanged: (index) {
              widget.onPageChanged(index + 1);
              setState(() {});
            },
            itemBuilder: (context, index) {
              final page = index + 1;
              return ColoredBox(
                color: const Color(0xFFF4EBD8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [_pageContent(page), _ayahPickerButton(page)],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _downloadBanner(BuildContext context) {
    final q = context.q;
    return Material(
      color: q.surfaceAlt,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: q.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${MushafImageStore.edition} — 604 صفحة. نزّل الصفحة الحالية أو المصحف كاملاً للعمل دون إنترنت.',
                    style: TextStyle(
                      color: q.textMuted,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_busy) ...[
              LinearProgressIndicator(
                value: _progress > 0 ? _progress : null,
              ),
              const SizedBox(height: 5),
              ValueListenableBuilder<String>(
                valueListenable: MushafImageStore.status,
                builder: (_, text, __) =>
                    Text(text, style: TextStyle(color: q.textMuted, fontSize: 11)),
              ),
            ] else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _download,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('تنزيل صفحات المصحف الـ604'),
                ),
              ),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}

