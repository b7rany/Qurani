import 'package:material_ui/material_ui.dart';

class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  String _riwayah = 'حفص عن عاصم';
  String _edition = 'المصحف برواية حفص';
  bool _pageMode = true;

  static const _riwayat = [
    ('حفص عن عاصم', 'حفص'),
    ('ورش عن نافع', 'ورش'),
    ('قالون عن نافع', 'قالون'),
  ];

  static const _editions = [
    'المصحف برواية حفص',
    'مصحف المدينة النبوية',
    'مصحف التجويد الملون',
  ];

  static const _green = Color(0xFF064B35);
  static const _deepGreen = Color(0xFF023A2A);
  static const _gold = Color(0xFFE8B943);
  static const _cream = Color(0xFFFFEFC9);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _deepGreen,
        drawer: Drawer(
          backgroundColor: _green,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const Text('قرآني', textAlign: TextAlign.center,
                    style: TextStyle(color: _gold, fontSize: 30, fontWeight: FontWeight.w900)),
                const Divider(color: _gold),
                for (final item in [
                  ( 'المصحف الشريف', Icons.menu_book_rounded ),
                  ( 'التفسير وأسباب النزول', Icons.auto_stories_rounded ),
                  ( 'أحكام التجويد', Icons.palette_rounded ),
                  ( 'الاستماع للقراء', Icons.headphones_rounded ),
                  ( 'الحفظ والختمات', Icons.flag_rounded ),
                  ( 'صحيح البخاري', Icons.verified_rounded ),
                  ( 'صحيح مسلم', Icons.library_books_rounded ),
                  ( 'البحث والمفضلة', Icons.search_rounded ),
                ])
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B6044),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _gold.withValues(alpha: .55)),
                      ),
                      child: Icon(item.$2, color: _gold, size: 23),
                    ),
                    title: Text(item.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                    onTap: () {
                      Navigator.pop(context);
                      if (item.$1 != 'المصحف الشريف') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('قسم ${item.$1} قيد التجهيز بالمصادر المعتمدة')),
                        );
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFF075638), Color(0xFF013A2A), Color(0xFF002C21)],
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'الإعدادات',
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        backgroundColor: _cream,
                        builder: (context) => const SafeArea(
                          child: Padding(
                            padding: EdgeInsets.all(22),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Text('إعدادات قرآني', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                              ListTile(leading: Icon(Icons.brightness_6), title: Text('الوضع الليلي والنهاري')),
                              ListTile(leading: Icon(Icons.text_fields), title: Text('حجم الخط')),
                            ]),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.settings, color: _gold, size: 31),
                    ),
                    const Spacer(),
                    const Column(
                      children: [
                        Text('قرآني', style: TextStyle(color: _gold, fontSize: 39,
                          fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 8)])),
                        Text('Qurani', style: TextStyle(color: _cream, fontSize: 17,
                          fontWeight: FontWeight.w600, letterSpacing: 2)),
                      ],
                    ),
                    const Spacer(),
                    Builder(builder: (context) => IconButton(
                      tooltip: 'القائمة',
                      onPressed: () => Scaffold.of(context).openDrawer(),
                      icon: const Icon(Icons.menu, color: _gold, size: 34),
                    )),
                  ],
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                  decoration: BoxDecoration(
                    color: _green,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: _gold, width: 3),
                    boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 12, offset: Offset(0, 5))],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_awesome, color: _gold, size: 25),
                      SizedBox(width: 13),
                      Flexible(child: Text('اختر مصحفك', textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 31, fontWeight: FontWeight.w900))),
                      SizedBox(width: 13),
                      Icon(Icons.auto_awesome, color: _gold, size: 25),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    width: 166,
                    height: 224,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0B6848), Color(0xFF013A2A), Color(0xFF00291F)],
                      ),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: _gold, width: 3),
                      boxShadow: const [
                        BoxShadow(color: Colors.black54, blurRadius: 15, offset: Offset(0, 7)),
                      ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFFFD979), width: 1.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.auto_awesome, color: _gold, size: 18),
                          const SizedBox(height: 8),
                          const Icon(Icons.menu_book_rounded, color: Color(0xFFFFE7A0), size: 72),
                          const SizedBox(height: 7),
                          const Text('الْقُرْآنُ الْكَرِيمُ',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: _cream, fontSize: 17, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 7),
                          Container(width: 54, height: 2, color: _gold),
                          const SizedBox(height: 5),
                          const Text('مصحف شريف',
                            style: TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _sectionTitle('روايات المصحف'),
                const SizedBox(height: 12),
                Row(
                  children: _riwayat.map((item) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _RiwayahCard(
                        title: item.$1, shortName: item.$2, selected: _riwayah == item.$1,
                        onTap: () => setState(() => _riwayah = item.$1),
                      ),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 23),
                _sectionTitle('طبعة المصحف'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: _cream, borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _gold, width: 2.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _editions.contains(_edition) ? _edition : _editions.first,
                      isExpanded: true,
                      dropdownColor: _cream,
                      icon: const Icon(Icons.keyboard_arrow_down, color: _green, size: 30),
                      style: const TextStyle(color: Colors.black87, fontSize: 19, fontWeight: FontWeight.w800),
                      items: _editions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (value) { if (value != null) setState(() => _edition = value); },
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  decoration: BoxDecoration(color: _cream, borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _gold, width: 2)),
                  child: Row(children: [
                    Expanded(child: _modeButton('نص الآيات', Icons.format_list_bulleted, !_pageMode,
                      () => setState(() => _pageMode = false))),
                    Expanded(child: _modeButton('صفحات المصحف', Icons.menu_book, _pageMode,
                      () => setState(() => _pageMode = true))),
                  ]),
                ),
                const SizedBox(height: 24),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFFD96A), Color(0xFFE9A91E), Color(0xFFFFD66A)]),
                    borderRadius: BorderRadius.circular(42),
                    border: Border.all(color: const Color(0xFFFFE9A2), width: 3),
                    boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 5))],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تم اعتماد $_riwayah — $_edition. سيتم فتح القراءة عند ربط صفحات المصحف الموثقة.')),
                    ),
                    icon: const Icon(Icons.check_circle, size: 34, color: _green),
                    label: const Text('اعتماد الاختيارات', style: TextStyle(color: _deepGreen,
                      fontSize: 23, fontWeight: FontWeight.w900)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                      minimumSize: const Size.fromHeight(66),
                    ),
                  ),
                ),
                const SizedBox(height: 27),
                Container(height: 2, color: _gold),
                const SizedBox(height: 12),
                const Text('إعداد وتصميم: طارق البحراني', textAlign: TextAlign.center,
                  style: TextStyle(color: _gold, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 7),
                const Text('نسأل الله أن يجعله عملاً نافعاً', textAlign: TextAlign.center,
                  style: TextStyle(color: _cream, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 7),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFEFC9), Color(0xFFFFD979)]),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _gold, width: 2),
      ),
      child: Text(title, style: const TextStyle(color: _deepGreen, fontSize: 20, fontWeight: FontWeight.w900)),
    ),
  );

  Widget _modeButton(String title, IconData icon, bool selected, VoidCallback onTap) =>
    Material(
      color: selected ? _green : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16), onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 7),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: selected ? _cream : _green, size: 25),
            const SizedBox(width: 7),
            Flexible(child: Text(title, textAlign: TextAlign.center,
              style: TextStyle(color: selected ? Colors.white : _deepGreen, fontWeight: FontWeight.w900, fontSize: 15))),
          ]),
        ),
      ),
    );
}

class _RiwayahCard extends StatelessWidget {
  const _RiwayahCard({required this.title, required this.shortName, required this.selected, required this.onTap});
  final String title;
  final String shortName;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? const Color(0xFFE9F5C9) : const Color(0xFFFFF0CE),
    borderRadius: BorderRadius.circular(24),
    child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(24),
      child: Container(
        constraints: const BoxConstraints(minHeight: 148),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? const Color(0xFF72C84A) : const Color(0xFFE8B943), width: selected ? 3 : 2),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 7, offset: Offset(0, 4))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
          Stack(alignment: Alignment.topRight, children: [
            Icon(Icons.menu_book_rounded, size: 44, color: const Color(0xFF4D3519)),
            if (selected) const CircleAvatar(radius: 11, backgroundColor: Color(0xFF176B35),
              child: Icon(Icons.check, size: 15, color: Colors.white)),
          ]),
          const SizedBox(height: 5),
          Text(title, textAlign: TextAlign.center, maxLines: 2,
            style: const TextStyle(color: Color(0xFF14251C), fontSize: 14, height: 1.15, fontWeight: FontWeight.w900)),
        ]),
      ),
    ),
  );
}
