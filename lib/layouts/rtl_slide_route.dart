import 'package:flutter/material.dart';

/// Page route with direction-aware slide transition from the end.
///
/// In LTR, the new page enters from the right (Offset(1, 0) -> Offset.zero).
/// In RTL, the new page enters from the left (Offset(-1, 0) -> Offset.zero).
class RtlSlideRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  RtlSlideRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final isRtl = Directionality.of(context) == TextDirection.rtl;
            // LTR slides from right (+1.0); RTL slides from left (-1.0)
            final beginOffset = isRtl ? const Offset(-1.0, 0.0) : const Offset(1.0, 0.0);
            const endOffset = Offset.zero;
            final curve = Curves.easeInOutCubic;

            final tween = Tween<Offset>(begin: beginOffset, end: endOffset)
                .chain(CurveTween(curve: curve));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 320),
          reverseTransitionDuration: const Duration(milliseconds: 280),
        );
}

/// Page route with direction-aware slide transition from the start.
///
/// In LTR, the new page enters from the left (Offset(-1, 0) -> Offset.zero).
/// In RTL, the new page enters from the right (Offset(1, 0) -> Offset.zero).
class StartSlideRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  StartSlideRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final isRtl = Directionality.of(context) == TextDirection.rtl;
            // LTR slides from left (-1.0); RTL slides from right (+1.0)
            final beginOffset = isRtl ? const Offset(1.0, 0.0) : const Offset(-1.0, 0.0);
            const endOffset = Offset.zero;
            final curve = Curves.easeInOutCubic;

            final tween = Tween<Offset>(begin: beginOffset, end: endOffset)
                .chain(CurveTween(curve: curve));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 320),
          reverseTransitionDuration: const Duration(milliseconds: 280),
        );
}
