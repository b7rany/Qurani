import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the Arabic Qurani home screen with three-column sections', (tester) async {
    await tester.pumpWidget(const QuraniApp());
    await tester.pumpAndSettle();

    expect(find.text('قرآني'), findsOneWidget);
    expect(find.text('الأقسام الرئيسية'), findsOneWidget);
    expect(find.text('المصحف'), findsOneWidget);
    expect(find.text('التفسير'), findsOneWidget);
    expect(find.text('علوم القرآن'), findsOneWidget);
  });

  testWidgets('opens a section and displays its child pages', (tester) async {
    await tester.pumpWidget(const QuraniApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();

    expect(find.text('فهرس السور'), findsOneWidget);
    expect(find.text('مصحف المدينة'), findsOneWidget);
  });

  testWidgets('opens a content leaf with source verification notice', (tester) async {
    await tester.pumpWidget(const QuraniApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فهرس السور'));
    await tester.pumpAndSettle();

    expect(find.text('هذا الفرع ضمن نطاق التطبيق.'), findsOneWidget);
    expect(find.textContaining('لن نعرض نصوصاً قرآنية أو تفاسير تجريبية.'), findsOneWidget);
  });

  testWidgets('saves and applies list layout preference', (tester) async {
    await tester.pumpWidget(const QuraniApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ترتيب القوائم'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(find.text('قائمة — قسم في كل سطر'));
    await tester.tap(find.text('حفظ الترتيب'));
    await tester.pumpAndSettle();

    expect(find.text('محتوى قرآني وأدوات دراسة تعمل دون اتصال.'), findsOneWidget);
    expect(find.text('الأقسام الرئيسية'), findsOneWidget);
    expect(find.byTooltip('إعدادات ترتيب الأقسام'), findsNothing);
  });
}
