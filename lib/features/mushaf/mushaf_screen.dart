import 'package:material_ui/material_ui.dart';

import '../../core/settings/settings_controller.dart';
import '../../core/quran/mushaf_image_store.dart';
import '../../core/theme/app_colors.dart';
import '../reader/reader_screen.dart';
import '../content/content_library_screen.dart';
import 'quran_index_screen.dart';

class MushafScreen extends StatelessWidget {
  const MushafScreen({super.key, required this.onOpenMenu, required this.onOpenSettings});
  final VoidCallback onOpenMenu;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final s = SettingsScope.of(context);
    final q = context.q;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: q.background,
      body: SafeArea(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            child: Row(children: [
              IconButton(onPressed: onOpenMenu, icon: const Icon(Icons.menu_rounded)),
              Expanded(child: Column(children: [
                Text('المصحف الشريف', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: q.textStrong, fontSize: 21, fontWeight: FontWeight.w900)),
                Text(s.edition, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: q.textMuted, fontSize: 11)),
              ])),
              IconButton(onPressed: onOpenSettings, icon: const Icon(Icons.tune_rounded)),
            ]),
          )),
          SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverToBoxAdapter(child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
                  colors: [Color(0xFF155B43), Color(0xFF0A382C)]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(children: [
                Container(width: 76, height: 96,
                  decoration: BoxDecoration(color: const Color(0xFF0A4735), borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFD9B66C), width: 2)),
                  child: const Icon(Icons.menu_book_rounded, color: Color(0xFFE8D9B8), size: 58)),
                const SizedBox(width: 15),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('مصحفك بين يديك', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                  SizedBox(height: 7),
                  Text('اقرأ القرآن المعتمد على حفص عن عاصم، مع صفحات الطبعة التي تختارها.', style: TextStyle(color: Color(0xFFE8D9B8), height: 1.6, fontSize: 12)),
                  SizedBox(height: 8),
                  Text('حفص عن عاصم', style: TextStyle(color: Color(0xFFC8DDCF), fontSize: 10)),
                ])),
              ]),
            ))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            sliver: SliverToBoxAdapter(child: FutureBuilder<int>(
              future: MushafImageStore.completedPages(),
              builder: (context, snapshot) {
                final done = snapshot.data ?? 0;
                final ready = done == MushafImageStore.pageCount;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const ContentLibraryScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: q.surface, borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: ready ? scheme.primary : q.border)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Icon(ready ? Icons.check_circle_rounded : Icons.cloud_download_outlined,
                          color: ready ? Colors.green : scheme.primary),
                        const SizedBox(width: 10),
                        Expanded(child: Text(
                          ready ? 'صور المصحف جاهزة دون إنترنت' : 'تنزيل صور صفحات مصحف المدينة',
                          style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w900))),
                        Text('$done / ${MushafImageStore.pageCount}',
                          style: TextStyle(color: q.textMuted, fontSize: 12, fontWeight: FontWeight.w700)),
                      ]),
                      const SizedBox(height: 10),
                      ClipRRect(borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(minHeight: 7,
                          value: done / MushafImageStore.pageCount)),
                      if (!ready) ...[
                        const SizedBox(height: 8),
                        Text('اضغط للتنزيل أو الاستكمال من حيث توقفت',
                          style: TextStyle(color: q.textMuted, fontSize: 11)),
                      ],
                    ]),
                  ),
                );
              },
            ))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
            sliver: SliverToBoxAdapter(child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(color: q.surface, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: q.border)),
              child: Row(children: [
                Icon(Icons.verified_rounded, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('القراءة المعتمدة', style: TextStyle(color: q.textMuted, fontSize: 11)),
                  const SizedBox(height: 3),
                  Text('حفص عن عاصم', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w900)),
                ])),
                Icon(Icons.lock_rounded, color: q.textMuted, size: 18),
              ]),
            ))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
            sliver: SliverToBoxAdapter(child: _SectionHeading(title: 'شكل الطبعة', subtitle: 'الطبعة المعتمدة: مصحف المدينة'))),
          SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverList(delegate: SliverChildBuilderDelegate((context, index) {
              final edition = editionOptions[index];
              final selected = s.edition == edition;
              const icons = [Icons.auto_stories_rounded];
              return Padding(padding: const EdgeInsets.only(bottom: 9), child: Material(
                color: q.surface, borderRadius: BorderRadius.circular(17),
                child: InkWell(
                  borderRadius: BorderRadius.circular(17), onTap: () => s.setEdition(edition),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: selected ? scheme.primary : q.border, width: selected ? 1.8 : 1)),
                    child: Row(children: [
                      CircleAvatar(backgroundColor: selected ? q.tintA : q.surfaceAlt,
                        child: Icon(icons[index], color: selected ? scheme.primary : q.textMuted)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(edition, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w800))),
                      if (selected) Icon(Icons.check_circle_rounded, color: scheme.primary),
                    ]),
                  ),
                ),
              ));
            }, childCount: editionOptions.length))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            sliver: SliverToBoxAdapter(child: Column(children: [
              Container(padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: q.surfaceAlt, borderRadius: BorderRadius.circular(15)),
                child: Row(children: [
                  Expanded(child: _ModeButton(title: 'نص الآيات', icon: Icons.format_list_bulleted_rounded,
                    selected: !s.pageMode, onTap: () => s.setPageMode(false))),
                  Expanded(child: _ModeButton(title: 'صفحات المصحف', icon: Icons.menu_book_rounded,
                    selected: s.pageMode, onTap: () => s.setPageMode(true))),
                ])),
              const SizedBox(height: 13),
              SizedBox(width: double.infinity, child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ReaderScreen())),
                icon: const Icon(Icons.chrome_reader_mode_rounded), label: const Text('فتح المصحف'),
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              )),
              const SizedBox(height: 9),
              SizedBox(width: double.infinity, child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const QuranIndexScreen())),
                icon: const Icon(Icons.format_list_numbered_rtl_rounded),
                label: const Text('فهرس السور والأجزاء والموضوعات'),
              )),
              const SizedBox(height: 9),
              SizedBox(width: double.infinity, child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const ContentLibraryScreen())),
                icon: const Icon(Icons.cloud_download_outlined),
                label: const Text('إدارة مكتبة المصحف دون إنترنت'),
              )),
              const SizedBox(height: 7),
              Text('القرآن والتفاسير وأسباب النزول مدمجة في التطبيق. نزّل صفحات مصحف المدينة عند الحاجة.',
                textAlign: TextAlign.center, style: TextStyle(color: q.textMuted, fontSize: 11)),
            ]))),
        ]),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});
  final String title, subtitle;
  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: q.textStrong, fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(subtitle, style: TextStyle(color: q.textMuted, fontSize: 11)),
      ])),
      Container(width: 32, height: 3, decoration: BoxDecoration(color: q.gold, borderRadius: BorderRadius.circular(5))),
    ]);
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? q.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: selected ? Border.all(color: scheme.primary.withValues(alpha: 0.35)) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: selected ? scheme.primary : q.textMuted),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? q.textStrong : q.textMuted,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
