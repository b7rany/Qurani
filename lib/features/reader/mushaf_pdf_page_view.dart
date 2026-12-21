import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';

import '../../core/theme/app_colors.dart';
import '../../core/quran/mushaf_pdf_store.dart';

/// وضع «صفحات المصحف».
/// - إن كان ملف الصفحات المصوّرة منزّلاً: يعرضه مع التكبير.
/// - وإلا: يعرض [fallback] (صفحات المصحف من النص المخزّن في التطبيق)
///   فتبقى القراءة دون إنترنت متاحة دائماً، مع شريط لتنزيل الصور الأصلية.
class MushafPdfPageView extends StatefulWidget {
  const MushafPdfPageView({
    super.key,
    required this.edition,
    required this.page,
    required this.onPageChanged,
    required this.fallback,
  });

  final String edition;
  final int page;
  final ValueChanged<int> onPageChanged;
  final Widget fallback;

  @override
  State<MushafPdfPageView> createState() => _MushafPdfPageViewState();
}

class _MushafPdfPageViewState extends State<MushafPdfPageView> {
  PdfControllerPinch? _controller;
  int _offset = 0;
  bool _busy = false;
  bool _hidden = false;
  double? _progress;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkLocalFile();
  }

  @override
  void didUpdateWidget(covariant MushafPdfPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.edition != widget.edition) {
      _controller?.dispose();
      _controller = null;
      _error = null;
      _checkLocalFile();
    } else if (oldWidget.page != widget.page && _controller != null) {
      final target = widget.page + _offset;
      if (_controller!.page != target) _controller!.jumpToPage(target);
    }
  }

  Future<void> _checkLocalFile() async {
    final edition = widget.edition;
    final file = await MushafPdfStore.existingFile(edition);
    if (!mounted || file == null || edition != widget.edition) return;
    await _open(file.path);
  }

  Future<void> _open(String path) async {
    try {
      final document = await PdfDocument.openFile(path);
      final offset = (document.pagesCount - MushafPdfStore.mushafPages)
          .clamp(0, 40)
          .toInt();
      if (!mounted) {
        await document.close();
        return;
      }
      final initial =
          (widget.page + offset).clamp(1, document.pagesCount).toInt();
      setState(() {
        _offset = offset;
        _controller = PdfControllerPinch(
          document: Future<PdfDocument>.value(document),
          initialPage: initial,
        );
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'تعذر فتح ملف المصحف: $error');
    }
  }

  Future<void> _download() async {
    if (_busy || !MushafPdfStore.supports(widget.edition)) return;
    setState(() {
      _busy = true;
      _progress = null;
      _error = null;
    });
    try {
      final file = await MushafPdfStore.download(
        widget.edition,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _progress = total == null || total <= 0
                ? null
                : (received / total).clamp(0.0, 1.0);
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _progress = 1;
      });
      await _open(file.path);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'تعذر تنزيل صور المصحف: $error';
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller != null) {
      return ColoredBox(
        color: const Color(0xFFF4EBD8),
        child: PdfViewPinch(
          controller: controller,
          scrollDirection: Axis.horizontal,
          onPageChanged: (page) =>
              widget.onPageChanged((page - _offset).clamp(1, 604).toInt()),
          padding: 8,
        ),
      );
    }
    if (!MushafPdfStore.supports(widget.edition) || _hidden) {
      return widget.fallback;
    }
    return Column(
      children: [
        _banner(context),
        Expanded(child: widget.fallback),
      ],
    );
  }

  Widget _banner(BuildContext context) {
    final q = context.q;
    return Material(
      color: q.surfaceAlt,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.offline_pin_rounded, color: q.accent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'الصفحات تعمل الآن دون إنترنت من نص المصحف المضمّن. '
                    'يمكنك اختيارياً تنزيل صور مصحف المدينة الأصلية.',
                    style: TextStyle(
                      color: q.textMuted,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'إخفاء',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _hidden = true),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
            if (_busy) ...[
              const SizedBox(height: 6),
              LinearProgressIndicator(value: _progress),
              const SizedBox(height: 4),
              Text(
                _progress == null
                    ? 'جارٍ تنزيل المصحف...'
                    : 'تم تنزيل ${(_progress! * 100).round()}٪',
                style: TextStyle(color: q.textMuted, fontSize: 11),
              ),
            ] else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _download,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    _error == null ? 'تنزيل صور الصفحات' : 'إعادة المحاولة',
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
