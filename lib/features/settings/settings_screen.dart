import 'package:material_ui/material_ui.dart';

import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../content/content_library_screen.dart';
import '../reciters/reciters_screen.dart';
import 'data_transfer_screen.dart';

/// شاشة الإعدادات. تُستخدم كتبويب (بدون شريط علوي) أو كصفحة مستقلة ([showAppBar]).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.showAppBar = false});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final body = _SettingsBody(showTitle: !showAppBar);
    if (!showAppBar) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات'), centerTitle: true),
      body: body,
    );
  }
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody({required this.showTitle});

  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final s = SettingsScope.of(context);
    final q = context.q;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (showTitle)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 14),
            child: Text(
              'الإعدادات',
              style: TextStyle(color: q.textStrong, fontSize: 28, fontWeight: FontWeight.w800),
            ),
          ),
        _Section(
          title: 'المظهر',
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('السمة', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<QuraniThemeChoice>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: QuraniThemeChoice.green, label: Text('نهاري')),
                        ButtonSegment(value: QuraniThemeChoice.night, label: Text('ليلي')),
                        ButtonSegment(value: QuraniThemeChoice.system, label: Text('تلقائي')),
                      ],
                      selected: {s.themeChoice},
                      onSelectionChanged: (value) => s.setThemeChoice(value.first),
                    ),
                  ),
                ],
              ),
            ),
            _SliderTile(
              title: 'حجم الخط',
              valueLabel: '${(s.fontScale * 100).round()}٪',
              value: s.fontScale,
              min: SettingsController.minFontScale,
              max: SettingsController.maxFontScale,
              divisions: 13,
              onChanged: s.setFontScale,
            ),
            _SliderTile(
              title: 'تباعد الأسطر',
              valueLabel: s.lineHeight.toStringAsFixed(1),
              value: s.lineHeight,
              min: SettingsController.minLineHeight,
              max: SettingsController.maxLineHeight,
              divisions: 10,
              onChanged: s.setLineHeight,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: q.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: q.border),
                ),
                child: Text(
                  'نص تجريبي لمعاينة حجم الخط وتباعد الأسطر أثناء القراءة.',
                  style: TextStyle(color: q.textStrong, height: s.lineHeight),
                ),
              ),
            ),
          ],
        ),
        _Section(
          title: 'التنبيهات',
          children: [
            SwitchListTile(
              secondary: Icon(Icons.notifications_active_outlined, color: q.accent),
              title: Text('تذكير سورة الكهف يوم الجمعة', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
              subtitle: Text(
                s.fridayKahfReminderEnabled
                    ? 'مفعّل كل جمعة الساعة 9:00 صباحاً'
                    : 'معطّل — فعّله ليصلك التذكير كل جمعة الساعة 9:00 صباحاً',
                style: TextStyle(color: q.textMuted, fontSize: 12),
              ),
              value: s.fridayKahfReminderEnabled,
              onChanged: (value) async {
                final enabled = await s.setFridayKahfReminderEnabled(value);
                if (!context.mounted) return;
                if (value && !enabled) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('لم يتم منح إذن الإشعارات. يمكنك تفعيله من إعدادات الجهاز.')),
                  );
                }
              },
            ),
          ],
        ),
        _Section(
          title: 'القراءة',
          children: [
            ListTile(
              leading: Icon(Icons.verified_rounded, color: q.accent),
              title: Text('القراءة المعتمدة', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
              subtitle: Text('حفص عن عاصم', style: TextStyle(color: q.textMuted)),
            ),
            _DropdownTile(
              title: 'طبعة المصحف',
              value: s.edition,
              options: editionOptions,
              onChanged: s.setEdition,
            ),
            SwitchListTile(
              title: Text('العرض بصفحات المصحف', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
              subtitle: Text(
                s.pageMode ? 'صفحات المصحف' : 'نص الآيات',
                style: TextStyle(color: q.textMuted),
              ),
              value: s.pageMode,
              onChanged: s.setPageMode,
            ),
          ],
        ),
        _Section(
          title: 'الصوت والمكتبة',
          children: [
            ListTile(
              leading: Icon(Icons.headphones_rounded, color: q.accent),
              title: Text('القراء والتلاوات', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
              subtitle: Text('استعرض القراء واختر السورة للاستماع', style: TextStyle(color: q.textMuted, fontSize: 12)),
              trailing: Icon(Icons.chevron_left_rounded, color: q.textMuted),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RecitersScreen())),
            ),
            ListTile(
              leading: Icon(Icons.cloud_download_rounded, color: q.accent),
              title: Text('المكتبة دون إنترنت', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
              subtitle: Text('تنزيل حفص ومصحف المدينة والتفاسير وأسباب النزول', style: TextStyle(color: q.textMuted, fontSize: 12)),
              trailing: Icon(Icons.chevron_left_rounded, color: q.textMuted),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ContentLibraryScreen())),
            ),
          ],
        ),
        _Section(
          title: 'البيانات الشخصية',
          children: [
            ListTile(
              leading: Icon(Icons.sync_alt_rounded, color: q.accent),
              title: Text('نقل البيانات', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
              subtitle: Text('تصدير نسخة احتياطية أو استعادة بياناتك من ملف', style: TextStyle(color: q.textMuted, fontSize: 12)),
              trailing: Icon(Icons.chevron_left_rounded, color: q.textMuted),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const DataTransferScreen(),
              )),
            ),
          ],
        ),
        _Section(
          title: 'حول التطبيق',
          children: [
            ListTile(
              leading: Icon(Icons.info_outline_rounded, color: q.accent),
              title: Text('عن قرآني', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'قرآني',
                applicationLegalese: 'إعداد وتصميم: طارق البحراني',
              ),
            ),
            ListTile(
              leading: Icon(Icons.fact_check_outlined, color: q.accent),
              title: Text('المصادر والتراخيص', style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
              onTap: () => showSourcesDialog(context),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Center(
          child: TextButton.icon(
            onPressed: () => _confirmReset(context, s),
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('إعادة ضبط الإعدادات'),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context, SettingsController s) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إعادة ضبط الإعدادات'),
        content: const Text('ستعود كل الإعدادات إلى قيمها الأصلية.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              s.reset();
              Navigator.pop(dialogContext);
            },
            child: const Text('إعادة الضبط'),
          ),
        ],
      ),
    );
  }
}

/// نافذة سياسة المصادر المختصرة، تُستخدم من الإعدادات ومن القائمة الجانبية.
Future<void> showSourcesDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('المصادر والتراخيص'),
      content: const SingleChildScrollView(child: Text(
        'رواية حفص عن عاصم: بيانات النص العثماني ومواضع الصفحات والسطور من بيانات مجمع الملك فهد لطباعة المصحف الشريف.\n\n'
        'مصحف المدينة النبوية: صفحات مصحف المدينة برواية حفص بصيغة SVG عالية الدقة، تُنزّل على أجزاء قابلة للاستكمال وتحفظ محلياً.\n\n'
        'التفسير الميسر والتفسير المختصر وأسباب النزول: بيانات من قاعدة مركز تفسير للدراسات القرآنية، مع إظهار أسباب النزول للآيات التي لها توثيق في المصدر. الترخيص CC BY 4.0، مع نسبة المحتوى إلى مركز تفسير (tafsir.net).\n\n'
        'تُنزّل المحتويات المعتمدة وتحفظ محلياً للعمل دون اتصال. التلاوات الصوتية مصدرها MP3Quran API، ويمكن تنزيل السورة المختارة وحفظها محلياً للاستماع دون اتصال. هذا التطبيق مخصص للقرآن الكريم وعلومه فقط، ولا يضم كتب الحديث.',
        style: TextStyle(height: 1.7),
      )),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('حسناً')),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Text(title, style: TextStyle(color: q.accent, fontWeight: FontWeight.w800, fontSize: 15)),
          ),
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: q.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: q.border)),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String title;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(title, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700))),
            Text(valueLabel, style: TextStyle(color: q.accent, fontWeight: FontWeight.w800)),
          ]),
          Slider(value: value, min: min, max: max, divisions: divisions, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _DropdownTile extends StatelessWidget {
  const _DropdownTile({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String title;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final q = context.q;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: q.textStrong, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: [for (final option in options) DropdownMenuItem(value: option, child: Text(option, overflow: TextOverflow.ellipsis))],
              onChanged: (value) { if (value != null) onChanged(value); },
            ),
          ),
        ],
      ),
    );
  }
}
