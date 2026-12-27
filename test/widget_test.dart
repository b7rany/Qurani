import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/app.dart';

void main() {
  testWidgets('shows the Arabic Qurani home screen', (tester) async {
    await tester.pumpWidget(const QuraniApp());

    expect(find.text('قرآني'), findsOneWidget);
    expect(find.text('الأقسام الرئيسية'), findsOneWidget);
    expect(find.text('المصحف'), findsOneWidget);
  });
}
