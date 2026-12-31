import 'package:flutter/material.dart';

/// Shared motion tokens for Qurani.
///
/// Motion stays subtle so reading remains the visual priority.
abstract final class QuraniMotion {
  static const pageDuration = Duration(milliseconds: 320);
  static const pageReverseDuration = Duration(milliseconds: 240);
  static const layoutDuration = Duration(milliseconds: 280);
  static const pressDuration = Duration(milliseconds: 110);
  static const entranceDuration = Duration(milliseconds: 260);

  static const pageCurve = Curves.easeOutCubic;
  static const layoutCurve = Curves.easeInOutCubic;
  static const pressCurve = Curves.easeOutCubic;

  static PageRoute<T> pageRoute<T>({required WidgetBuilder builder}) {
    return PageRouteBuilder<T>(
      transitionDuration: pageDuration,
      reverseTransitionDuration: pageReverseDuration,
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
          return child;
        }

        final curved = CurvedAnimation(
          parent: animation,
          curve: pageCurve,
          reverseCurve: Curves.easeInCubic,
        );

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.018),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static Widget fadeThrough(Widget child, Animation<double> animation, {bool reduceMotion = false}) {
    if (reduceMotion) return child;

    final curved = CurvedAnimation(
      parent: animation,
      curve: layoutCurve,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.985, end: 1).animate(curved),
        child: child,
      ),
    );
  }
}

/// Restrained tactile feedback for tappable cards and rows.
class QuraniPressable extends StatefulWidget {
  const QuraniPressable({
    super.key,
    required this.child,
    this.scale = 0.985,
  });

  final Widget child;
  final double scale;

  @override
  State<QuraniPressable> createState() => _QuraniPressableState();
}

class _QuraniPressableState extends State<QuraniPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: reduceMotion ? null : (_) => _setPressed(true),
      onPointerUp: reduceMotion ? null : (_) => _setPressed(false),
      onPointerCancel: reduceMotion ? null : (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? widget.scale : 1,
        duration: QuraniMotion.pressDuration,
        curve: QuraniMotion.pressCurve,
        child: widget.child,
      ),
    );
  }
}


/// A one-time, low-amplitude entrance for section rows.
class QuraniEntrance extends StatelessWidget {
  const QuraniEntrance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      return child;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: QuraniMotion.entranceDuration,
      curve: QuraniMotion.pageCurve,
      child: child,
      builder: (context, progress, animatedChild) {
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 7 * (1 - progress)),
            child: animatedChild,
          ),
        );
      },
    );
  }
}
