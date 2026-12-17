import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/app.dart';
import 'package:qurani/features/hadith/hadith_library_screen.dart';

void main() {
  testWidgets('Qurani opens the Arabic home screen with RTL navigation', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const QuraniApp());
    expect(find.text('قرآني'), findsOneWidget);
    expect(find.text('ورد اليوم'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('القرآن'), findsOneWidget);
    expect(find.text('التقدم'), findsOneWidget);
    expect(find.text('المحفوظات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('ابدأ الورد'), findsOneWidget);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Qurani opens the mushaf from the Arabic Quran tab', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const QuraniApp());
    await tester.tap(find.text('القرآن'));
    await tester.pumpAndSettle();
    expect(find.text('اختر مصحفك'), findsOneWidget);
    expect(find.text('روايات المصحف'), findsOneWidget);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Bukhari and Muslim are separate home destinations', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const QuraniApp());

    final bukhari = find.text('صحيح البخاري');
    await tester.ensureVisible(bukhari);
    await tester.tap(bukhari);
    await tester.pumpAndSettle();
    expect(find.text('صحيح البخاري'), findsNWidgets(2));
    expect(find.text('الإمام محمد بن إسماعيل البخاري'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    final muslim = find.text('صحيح مسلم');
    await tester.ensureVisible(muslim);
    await tester.tap(muslim);
    await tester.pumpAndSettle();
    expect(find.text('صحيح مسلم'), findsNWidgets(2));
    expect(find.text('الإمام مسلم بن الحجاج'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('hadith library clearly waits for verified source data', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: HadithLibraryScreen(collection: 'صحيح البخاري'),
    ));
    expect(find.text('صحيح البخاري'), findsNWidgets(2));
    expect(find.text('المحتوى قيد الربط بالمصدر المعتمد'), findsOneWidget);
    expect(find.textContaining('لن نعرض أحاديث أو أرقاماً تجريبية'), findsOneWidget);
  });
}
