import 'dart:io';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/quran/mushaf_svg_store.dart';
import '../../core/theme/app_colors.dart';

/// Displays locally downloaded Madinah Mushaf SVG pages with pinch zoom.
/// Pages not downloaded yet continue to use the bundled Quran text fallback.
class MushafSvgPageView extends StatefulWidget {
  const MushafSvgPageView({
    super.key,
    required this.page,
    required this.onPageChanged,
    required this.fallback,
  });

  final int page;
  final ValueChanged<int> onPageChanged;
  final Widget fallback;

  @override
  State<MushafSvgPageView> createState() => _MushafSvgPageViewState();
}

class _MushafSvgPageViewState extends State<MushafSvgPageView> {
  late final PageController _controller;
  File? _currentFile;
  bool _busy = false;
  int _completed = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.page - 1);
    _refresh();
  }

  @override
  void didUpdateWidget(covariant MushafSvgPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page && _controller.hasClients) {
      final current = _controller.page?.round();
      if (current != widget.page - 1) {
        _controller.jumpToPage(widget.page - 1);
      }
      _loadPage(widget.page);
    }
  }

  Future<void> _refresh() async {
    final count = await MushafSvgStore.completedPages();
    final file = await MushafSvgStore.pageFile(widget.page);
    if (!mounted) return;
    setState(() {
      _completed = count;
      _currentFile = file;
    });
  }

  Future<void> _loadPage(int page) async {
    final file = await MushafSvgStore.pageFile(page);
    if (!mounted) return;
    setState(() => _currentFile = file);
  }

  Future<void> _download() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await MushafSvgStore.download(onProgress: (done, total) {
        if (!mounted) return;
        setState(() => _completed = done);
      });
      await _refresh();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentFile == null) {
      return Column(
        children: [
          _downloadBanner(context),
          Expanded(child: widget.fallback),
        ],
      );
    }

    return ColoredBox(
      color: const Color(0xFFF4EBD8),
      child: PageView.builder(
        controller: _controller,
        itemCount: MushafSvgStore.pageCount,
        onPageChanged: (index) {
          widget.onPageChanged(index + 1);
          _loadPage(index + 1);
        },
        itemBuilder: (context, index) {
          final page = index + 1;
          return FutureBuilder<File?>(
            future: MushafSvgStore.pageFile(page),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final file = snapshot.data;
              if (file == null) return widget.fallback;
              return InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                boundaryMargin: const EdgeInsets.all(24),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: SvgPicture.file(
                      file,
                      fit: BoxFit.contain,
                      placeholderBuilder: (_) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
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
                    'صفحات مصحف المدينة بصيغة SVG — 604 صفحة. '
                    'يمكن تنزيلها على أجزاء، وتعمل الصفحات المكتملة دون إنترنت.',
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
                value: _completed / MushafSvgStore.pageCount,
              ),
              const SizedBox(height: 5),
              Text(
                '$_completed / ${MushafSvgStore.pageCount} صفحة',
                style: TextStyle(color: q.textMuted, fontSize: 11),
              ),
            ] else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _download,
                  icon: const Icon(Icons.download_rounded),
                  label: Text(
                    _completed == 0
                        ? 'تنزيل المصحف كاملاً'
                        : 'استكمال تنزيل المصحف ($_completed/604)',
                  ),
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
