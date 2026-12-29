import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('opens the bundled offline Madinah Mushaf viewer', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(const QuraniApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('مصحف المدينة'));
    await tester.pumpAndSettle();

    expect(find.text('مصحف المدينة'), findsOneWidget);
    expect(find.text('الصفحة 1 من 604'), findsOneWidget);
    expect(find.byTooltip('الانتقال إلى صفحة'), findsOneWidget);
    expect(find.byTooltip('حفظ علامة القراءة الحالية'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
