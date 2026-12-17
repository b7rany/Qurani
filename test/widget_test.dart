import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/app.dart';

void main() {
  testWidgets('home screen shows Qurani identity and creator credit', (tester) async {
    await tester.pumpWidget(const QuraniApp());
    expect(find.text('قرآني'), findsOneWidget);
    await tester.ensureVisible(find.text('إعداد وتصميم: طارق البحراني'));
    await tester.pumpAndSettle();
    expect(find.text('إعداد وتصميم: طارق البحراني'), findsOneWidget);
    expect(find.text('صحيح البخاري'), findsOneWidget);
    expect(find.text('صحيح مسلم'), findsOneWidget);
  });

  testWidgets('mushaf section opens edition and riwayah selection', (tester) async {
    await tester.pumpWidget(const QuraniApp());
    await tester.tap(find.text('ابدأ القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('اختر مصحفك'), findsOneWidget);
    expect(find.text('حفص عن عاصم'), findsOneWidget);
    expect(find.text('ورش عن نافع'), findsOneWidget);
    expect(find.text('صفحات المصحف'), findsOneWidget);
  });
}
