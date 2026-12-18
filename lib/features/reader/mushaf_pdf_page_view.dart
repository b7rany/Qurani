import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';

import '../../core/theme/app_colors.dart';
import '../../core/quran/mushaf_pdf_store.dart';

class MushafPdfPageView extends StatefulWidget {
  const MushafPdfPageView({
    super.key,
    required this.riwayah,
    required this.page,
    required this.onPageChanged,
  });

  final String riwayah;
  final int page;
  final ValueChanged<int> onPageChanged;

  @override
  State<MushafPdfPageView> createState() => _MushafPdfPageViewState();
}

class _MushafPdfPageViewState extends State<MushafPdfPageView> {
  File? _file;
  PdfControllerPinch? _controller;
  bool _busy = false;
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
    if (oldWidget.riwayah != widget.riwayah) {
      _controller?.dispose();
      _controller = null;
      _file = null;
      _error = null;
      _checkLocalFile();
    } else if (oldWidget.page != widget.page && _controller != null) {
      if (_controller!.page != widget.page) _controller!.jumpTo(widget.page);
    }
  }

  Future<void> _checkLocalFile() async {
    final file = await MushafPdfStore.existingFile(widget.riwayah);
    if (!mounted || file == null) return;
    setState(() {
      _file = file;
      _controller = PdfControllerPinch(
        document: PdfDocument.openFile(file.path),
        initialPage: widget.page.clamp(1, 604).toInt(),
      );
    });
  }

  Future<void> _download() async {
    if (_busy || !MushafPdfStore.supports(widget.riwayah)) return;
    setState(() {
      _busy = true;
      _progress = null;
      _error = null;
    });
    try {
      final file = await MushafPdfStore.download(
        widget.riwayah,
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
        _file = file;
        _controller = PdfControllerPinch(
          document: PdfDocument.openFile(file.path),
          initialPage: widget.page.clamp(1, 604).toInt(),
        );
        _busy = false;
        _progress = 1;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'تعذر تنزيل المصحف: ' + error.toString();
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
    final q = context.q;
    if (!MushafPdfStore.supports(widget.riwayah)) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'ملف صفحات هذه الرواية غير متوفر في مصدر المصاحف المرسل.\n'
            'الرواية متاحة كاملة في وضع نص الآيات.',
            textAlign: TextAlign.center,
            style: TextStyle(color: q.textStrong, height: 1.8),
          ),
        ),
      );
    }
    if (_controller != null) {
      return ColoredBox(
        color: const Color(0xFFF4EBD8),
        child: PdfViewPinch(
          controller: _controller!,
          scrollDirection: Axis.horizontal,
          onPageChanged: widget.onPageChanged,
          padding: const EdgeInsets.all(8),
        ),
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_rounded, size: 58, color: q.accent),
            const SizedBox(height: 12),
            Text(
              'صفحات المصحف الأصلية',
              style: TextStyle(
                color: q.textStrong,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'نزّل ملف المصحف مرة واحدة. بعد اكتمال التنزيل ستعمل الصفحات دون إنترنت. '
              'حجم الملف كبير وقد يستغرق التنزيل بعض الوقت.',
              textAlign: TextAlign.center,
              style: TextStyle(color: q.textMuted, height: 1.7),
            ),
            const SizedBox(height: 16),
            if (_busy) ...[
              SizedBox(
                width: 220,
                child: LinearProgressIndicator(value: _progress),
              ),
              const SizedBox(height: 8),
              Text(
                _progress == null
                    ? 'جارٍ تنزيل المصحف...'
                    : 'تم تنزيل ' + (_progress! * 100).round().toString() + '٪',
                style: TextStyle(color: q.textMuted),
              ),
            ] else
              FilledButton.icon(
                onPressed: _download,
                icon: const Icon(Icons.download_rounded),
                label: const Text('تنزيل المصحف للقراءة دون إنترنت'),
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
