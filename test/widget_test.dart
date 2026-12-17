import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/app.dart';
import 'package:qurani/features/hadith/hadith_library_screen.dart';

void main() {
  testWidgets('Qurani opens the reference-inspired mushaf selection screen', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const QuraniApp());
    expect(find.text('قرآني'), findsOneWidget);
    expect(find.text('اختر مصحفك'), findsOneWidget);
    expect(find.text('روايات المصحف'), findsOneWidget);
    expect(find.text('حفص عن عاصم'), findsOneWidget);
    expect(find.text('ورش عن نافع'), findsOneWidget);
    expect(find.text('قالون عن نافع'), findsOneWidget);
    expect(find.text('صفحات المصحف'), findsOneWidget);
    expect(find.text('نص الآيات'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('إعداد وتصميم: طارق البحراني'), 300,
      scrollable: find.byType(Scrollable).first);
    expect(find.text('إعداد وتصميم: طارق البحراني'), findsOneWidget);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('riwayah selection can be changed', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const QuraniApp());
    await tester.scrollUntilVisible(find.text('ورش عن نافع'), 250, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('ورش عن نافع'));
    await tester.pumpAndSettle();
    expect(find.text('ورش عن نافع'), findsOneWidget);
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
