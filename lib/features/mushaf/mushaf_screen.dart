import 'package:material_ui/material_ui.dart';

class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  String _riwayah = 'حفص عن عاصم';
  String _layout = 'مصحف المدينة';
  bool _pageMode = true;

  static const _riwayat = [
    'حفص عن عاصم',
    'ورش عن نافع',
    'قالون عن نافع',
  ];

  static const _layouts = [
    'مصحف المدينة',
    'مصحف مجمع الملك فهد',
    'طبعة أخرى موثقة',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المصحف الشريف'),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF124B3D),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.menu_book_rounded, color: Color(0xFFE7C98A), size: 34),
                  SizedBox(height: 12),
                  Text('اختر مصحفك', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text('يمكنك تحديد الرواية وشكل الطبعة قبل بدء القراءة.', style: TextStyle(color: Colors.white70, height: 1.6)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('الرواية', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 9),
            RadioGroup<String>(
              groupValue: _riwayah,
              onChanged: (next) {
                if (next != null) {
                  setState(() => _riwayah = next);
                }
              },
              child: Column(
                children: _riwayat.map((value) => RadioListTile<String>(
                  value: value,
                  title: Text(value),
                  secondary: const Icon(Icons.record_voice_over_outlined),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                )).toList(),
              ),
            ),
            const SizedBox(height: 14),
            Text('طبعة المصحف', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              initialValue: _layout,
              decoration: const InputDecoration(border: OutlineInputBorder(), prefixIcon: Icon(Icons.collections_bookmark_outlined)),
              items: _layouts.map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _layout = value);
                }
              },
            ),
            const SizedBox(height: 20),
            Text('طريقة العرض', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 9),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('صفحات المصحف'), icon: Icon(Icons.auto_stories_outlined)),
                ButtonSegment(value: false, label: Text('نص الآيات'), icon: Icon(Icons.text_fields_rounded)),
              ],
              selected: {_pageMode},
              onSelectionChanged: (value) => setState(() => _pageMode = value.first),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.secondaryContainer.withValues(alpha: .55),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_user_outlined),
                  SizedBox(width: 10),
                  Expanded(child: Text(
                    'لن نعرض نصاً قرآنياً تجريبياً. ستُفعّل القراءة بعد ربط ملفات المصحف المعتمدة ومراجعة تطابق الرواية والطبعة وترقيم الصفحات.',
                    style: TextStyle(height: 1.6),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حفظ اختيارات العرض لهذه الجلسة. ربط صفحات المصحف الموثقة قيد التنفيذ.')),
              ),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('اعتماد الاختيارات'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
            ),
          ],
        ),
      ),
    );
  }
}
