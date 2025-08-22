import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SlideTransitionPageBuilder {
  static CustomTransitionPage<T> buildSlideTransition<T extends Object?>({
    required Widget child,
    required GoRouterState state,
    SlideDirection direction = SlideDirection.rightToLeft,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        Offset begin;
        const Offset end = Offset.zero;

        switch (direction) {
          case SlideDirection.rightToLeft:
            begin = const Offset(1.0, 0.0);
            break;
          case SlideDirection.leftToRight:
            begin = const Offset(-1.0, 0.0);
            break;
          case SlideDirection.topToBottom:
            begin = const Offset(0.0, -1.0);
            break;
          case SlideDirection.bottomToTop:
            begin = const Offset(0.0, 1.0);
            break;
        }

        final tween = Tween(begin: begin, end: end);
        final offsetAnimation = animation.drive(
          tween.chain(CurveTween(curve: curve)),
        );

        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}

class FadeTransitionPageBuilder {
  static CustomTransitionPage<T> buildFadeTransition<T extends Object?>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: curve),
          child: child,
        );
      },
    );
  }
}

class ScaleTransitionPageBuilder {
  static CustomTransitionPage<T> buildScaleTransition<T extends Object?>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
    Alignment alignment = Alignment.center,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: curve),
          alignment: alignment,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}

class RotationTransitionPageBuilder {
  static CustomTransitionPage<T> buildRotationTransition<T extends Object?>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 400),
    Curve curve = Curves.easeInOut,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return RotationTransition(
          turns: Tween<double>(
            begin: 0.0,
            end: 0.25,
          ).animate(CurvedAnimation(parent: animation, curve: curve)),
          child: ScaleTransition(
            scale: CurvedAnimation(parent: animation, curve: curve),
            child: FadeTransition(opacity: animation, child: child),
          ),
        );
      },
    );
  }
}

class SlideAndFadeTransitionPageBuilder {
  static CustomTransitionPage<T>
  buildSlideAndFadeTransition<T extends Object?>({
    required Widget child,
    required GoRouterState state,
    SlideDirection direction = SlideDirection.rightToLeft,
    Duration duration = const Duration(milliseconds: 350),
    Curve slideCurve = Curves.easeOutCubic,
    Curve fadeCurve = Curves.easeInOut,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        Offset begin;
        const Offset end = Offset.zero;

        switch (direction) {
          case SlideDirection.rightToLeft:
            begin = const Offset(0.3, 0.0);
            break;
          case SlideDirection.leftToRight:
            begin = const Offset(-0.3, 0.0);
            break;
          case SlideDirection.topToBottom:
            begin = const Offset(0.0, -0.3);
            break;
          case SlideDirection.bottomToTop:
            begin = const Offset(0.0, 0.3);
            break;
        }

        final slideAnimation = Tween(
          begin: begin,
          end: end,
        ).animate(CurvedAnimation(parent: animation, curve: slideCurve));

        final fadeAnimation = CurvedAnimation(
          parent: animation,
          curve: fadeCurve,
        );

        return SlideTransition(
          position: slideAnimation,
          child: FadeTransition(opacity: fadeAnimation, child: child),
        );
      },
    );
  }
}

enum SlideDirection { rightToLeft, leftToRight, topToBottom, bottomToTop }

class HeroTransitionPageBuilder {
  static CustomTransitionPage<T> buildHeroTransition<T extends Object?>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 400),
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.1),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    );
  }
}
