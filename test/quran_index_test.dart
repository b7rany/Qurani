import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qurani/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openQuranSection(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const QuraniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();
  }

  testWidgets('surah index lists all 114 surahs', (tester) async {
    await openQuranSection(tester);
    await tester.tap(find.text('فهرس السور'));
    await tester.pumpAndSettle();

    expect(find.text('الفاتحة'), findsOneWidget);
    expect(find.text('البقرة'), findsOneWidget);
    expect(find.text('الناس'), findsOneWidget);
    expect(find.textContaining('114 آية'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('ayah index displays Arabic verses and opens reading', (tester) async {
    await openQuranSection(tester);
    await tester.tap(find.text('فهرس الآيات'));
    await tester.pumpAndSettle();

    expect(find.text('اختر السورة'), findsOneWidget);
    expect(find.textContaining('آيات سورة الفاتحة'), findsOneWidget);
    expect(find.textContaining('بِسْمِ اللَّهِ'), findsOneWidget);

    await tester.tap(find.textContaining('الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'));
    await tester.pumpAndSettle();
    expect(find.text('سورة الفاتحة'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('text reading is accessible from the Mushaf section', (tester) async {
    await openQuranSection(tester);
    await tester.tap(find.text('القراءة النصية'));
    await tester.pumpAndSettle();

    expect(find.text('سورة الفاتحة'), findsOneWidget);
    expect(find.byTooltip('تكبير الخط'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
