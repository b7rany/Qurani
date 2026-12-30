import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../quran/quran_data.dart';
import '../quran/quran_last_read_position.dart';

class MadinahMushafScreen extends StatefulWidget {
  const MadinahMushafScreen({super.key});

  @override
  State<MadinahMushafScreen> createState() => _MadinahMushafScreenState();
}

class _MadinahMushafScreenState extends State<MadinahMushafScreen> {
  static const int _pageCount = 604;
  static const String _lastPageKey = 'madinah_mushaf_last_page';

  late final PageController _pageController;
  int _currentPage = 1;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _restoreLastPage();
  }

  Future<void> _restoreLastPage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPage = prefs.getInt(_lastPageKey) ?? 1;
    final page = savedPage.clamp(1, _pageCount).toInt();

    if (!mounted) return;

    setState(() {
      _currentPage = page;
      _isLoading = false;
    });
    unawaited(_saveQuranPosition(page));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) {
        _pageController.jumpToPage(page - 1);
      }
    });
  }

  Future<void> _savePage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastPageKey, page);
  }

  void _onPageChanged(int index) {
    final page = index + 1;
    setState(() => _currentPage = page);
    unawaited(_savePage(page));
    unawaited(_saveQuranPosition(page));
  }

  Future<void> _saveQuranPosition(int page) async {
    final pageIndex = await QuranPageIndex.load();
    final firstAyah = pageIndex.page(page).ayahs.first;
    await QuranLastReadPosition.save(
      page: page,
      surahNumber: firstAyah.surahNumber,
      ayahNumber: firstAyah.ayahNumber,
    );
  }

  Future<void> _goToPage(int page) async {
    if (page < 1 || page > _pageCount || !_pageController.hasClients) {
      return;
    }

    await _pageController.animateToPage(
      page - 1,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _showPagePicker() async {
    final controller = TextEditingController(text: '$_currentPage');

    final selectedPage = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('الانتقال إلى صفحة'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(
            hintText: 'من 1 إلى 604',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) {
            final page = int.tryParse(controller.text.trim());
            if (page != null && page >= 1 && page <= _pageCount) {
              Navigator.of(dialogContext).pop(page);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final page = int.tryParse(controller.text.trim());
              if (page != null && page >= 1 && page <= _pageCount) {
                Navigator.of(dialogContext).pop(page);
              }
            },
            child: const Text('انتقال'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (selectedPage != null) {
      await _goToPage(selectedPage);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مصحف المدينة'),
        actions: [
          IconButton(
            tooltip: 'حفظ علامة القراءة الحالية',
            onPressed: () async {
              await _saveQuranPosition(_currentPage);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حفظ موضع القراءة.')),
              );
            },
            icon: const Icon(Icons.bookmark_add_outlined),
          ),
          IconButton(
            tooltip: 'الانتقال إلى صفحة',
            onPressed: _showPagePicker,
            icon: const Icon(Icons.find_in_page_outlined),
          ),
        ],
      ),
      body: ColoredBox(
        color: isDark ? const Color(0xFF000000) : const Color(0xFFFFF9EB),
        child: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : PageView.builder(
                    controller: _pageController,
                    itemCount: _pageCount,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) {
                      final page = index + 1;
                      final pageNumber = page.toString().padLeft(3, '0');
                      final assetPath =
                          'assets/mushaf/hafs/$pageNumber.svg';

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: Center(
                          child: InteractiveViewer(
                            minScale: 1,
                            maxScale: 4,
                            boundaryMargin: const EdgeInsets.all(24),
                            child: SvgPicture.asset(
                              assetPath,
                              fit: BoxFit.contain,
                              colorFilter: isDark
                                  ? const ColorFilter.matrix(<double>[
                                      -1, 0, 0, 0, 255,
                                      0, -1, 0, 0, 255,
                                      0, 0, -1, 0, 255,
                                      0, 0, 0, 1, 0,
                                    ])
                                  : null,
                              semanticsLabel: 'صفحة المصحف $page',
                              placeholderBuilder: (_) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'الصفحة السابقة',
                    onPressed: _currentPage > 1
                        ? () => _goToPage(_currentPage - 1)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                  TextButton.icon(
                    onPressed: _showPagePicker,
                    icon: const Icon(Icons.grid_3x3_outlined, size: 18),
                    label: Text('الصفحة $_currentPage من $_pageCount'),
                  ),
                  IconButton(
                    tooltip: 'الصفحة التالية',
                    onPressed: _currentPage < _pageCount
                        ? () => _goToPage(_currentPage + 1)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
