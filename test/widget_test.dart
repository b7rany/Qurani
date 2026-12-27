import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/app.dart';

void main() {
  testWidgets('shows the Arabic Qurani home screen with section cards', (tester) async {
    await tester.pumpWidget(const QuraniApp());

    expect(find.text('قرآني'), findsOneWidget);
    expect(find.text('الأقسام الرئيسية'), findsOneWidget);
    expect(find.text('المصحف'), findsOneWidget);
    expect(find.text('التفسير'), findsOneWidget);
    expect(find.text('علوم القرآن'), findsOneWidget);
  });

  testWidgets('opens a section and displays its child pages', (tester) async {
    await tester.pumpWidget(const QuraniApp());

    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();

    expect(find.text('فهرس السور'), findsOneWidget);
    expect(find.text('مصحف المدينة'), findsOneWidget);
  });

  testWidgets('opens a content leaf with source verification notice', (tester) async {
    await tester.pumpWidget(const QuraniApp());

    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فهرس السور'));
    await tester.pumpAndSettle();

    expect(find.text('هذا الفرع ضمن نطاق التطبيق.'), findsOneWidget);
    expect(find.textContaining('لن نعرض نصوصاً قرآنية أو تفاسير تجريبية.'), findsOneWidget);
  });
}
