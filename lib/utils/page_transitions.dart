import 'package:flutter/material.dart';

/// Custom page route builders used for every navigation in the app,
/// so each push/pop feels smooth and consistent (slide + fade).
class AppRoutes {
  AppRoutes._();

  /// Slides the new page in from the right while fading in.
  static Route<T> slideFromRight<T>(Widget page,
      {Duration duration = const Duration(milliseconds: 360)}) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  /// Simple fade-through transition (used for tab-style switches).
  static Route<T> fadeThrough<T>(Widget page,
      {Duration duration = const Duration(milliseconds: 320)}) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
  }
}
