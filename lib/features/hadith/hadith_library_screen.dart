import 'package:material_ui/material_ui.dart';

class HadithLibraryScreen extends StatelessWidget {
  const HadithLibraryScreen({super.key, required this.collection});

  final String collection;

  bool get _isBukhari => collection == 'صحيح البخاري';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final subtitle = _isBukhari
        ? 'الإمام محمد بن إسماعيل البخاري'
        : 'الإمام مسلم بن الحجاج';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(collection), centerTitle: true),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF124B3D),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.menu_book_rounded, color: Color(0xFFE7C98A), size: 34),
                  const SizedBox(height: 14),
                  Text(collection, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(subtitle, style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 12),
                  const Text('تصفح الأبواب وابحث في الأحاديث بعد ربط مصدر موثق للمتن والترقيم.',
                    style: TextStyle(color: Colors.white, height: 1.7)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                hintText: 'ابحث في $collection',
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onSubmitted: (_) => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('سيُفعّل البحث بعد إضافة قاعدة الأحاديث الموثقة.')),
              ),
            ),
            const SizedBox(height: 18),
            Card(
              elevation: 0,
              color: colors.surfaceContainerLow,
              child: const Padding(
                padding: EdgeInsets.all(18),
                child: Column(
                  children: [
                    Icon(Icons.verified_outlined, size: 34),
                    SizedBox(height: 10),
                    Text('المحتوى قيد الربط بالمصدر المعتمد',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 7),
                    Text(
                      'لن نعرض أحاديث أو أرقاماً تجريبية. ستظهر الأحاديث والأبواب هنا بعد اعتماد ملف موثوق يحدد الطبعة والترقيم وحقوق الاستخدام.',
                      textAlign: TextAlign.center,
                      style: TextStyle(height: 1.7),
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
