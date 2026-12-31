import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qurani/core/motion/qurani_motion.dart';

void main() {
  testWidgets('QuraniPressable scales down while the pointer is held', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: QuraniPressable(
              child: SizedBox(width: 120, height: 64),
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(QuraniPressable)),
    );
    await tester.pump(const Duration(milliseconds: 60));

    final pressed = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(pressed.scale, 0.985);

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 140));

    final released = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(released.scale, 1);
  });

  testWidgets('QuraniPressable respects reduced-motion settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const Scaffold(
            body: Center(
              child: QuraniPressable(
                child: SizedBox(width: 120, height: 64),
              ),
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(QuraniPressable)),
    );
    await tester.pump(const Duration(milliseconds: 60));

    final pressable = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(pressable.scale, 1);

    await gesture.up();
    await tester.pump();
  });

  testWidgets('fadeThrough can bypass transitions for reduced motion', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester);
    final child = const Text('المحتوى');
    Widget? result;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              final reduceMotion =
                  MediaQuery.maybeOf(context)?.disableAnimations ?? false;
              result = QuraniMotion.fadeThrough(
                child,
                controller,
                reduceMotion: reduceMotion,
              );
              return result!;
            },
          ),
        ),
      ),
    );

    expect(identical(result, child), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('QuraniEntrance settles to its final visible state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QuraniEntrance(
            child: Text('محتوى القسم'),
          ),
        ),
      ),
    );

    expect(find.text('محتوى القسم'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));

    final opacity = tester.widget<Opacity>(find.byType(Opacity).first);
    expect(opacity.opacity, 1);
  });

  testWidgets('QuraniEntrance skips animation when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: QuraniEntrance(
              child: Text('محتوى القسم'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('محتوى القسم'), findsOneWidget);
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
  });

}
