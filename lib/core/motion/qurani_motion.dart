import 'package:flutter/material.dart';

/// Shared motion tokens for Qurani.
///
/// Motion stays subtle so reading remains the visual priority.
abstract final class QuraniMotion {
  static const pageDuration = Duration(milliseconds: 320);
  static const pageReverseDuration = Duration(milliseconds: 240);
  static const layoutDuration = Duration(milliseconds: 280);

  static const pageCurve = Curves.easeOutCubic;
  static const layoutCurve = Curves.easeInOutCubic;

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

  static Widget fadeThrough(Widget child, Animation<double> animation) {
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
