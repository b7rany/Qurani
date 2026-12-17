import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/app.dart';

void main() {
  testWidgets('Qurani home screen shows Arabic app identity and creator credit', (tester) async {
    await tester.pumpWidget(const QuraniApp());
    expect(find.text('قرآني'), findsOneWidget);
    expect(find.text('إعداد وتصميم: طارق البحراني'), findsOneWidget);
    expect(find.text('صحيح البخاري'), findsOneWidget);
    expect(find.text('صحيح مسلم'), findsOneWidget);
  });
}
