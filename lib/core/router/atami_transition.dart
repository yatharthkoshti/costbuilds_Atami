import 'dart:ui';
import 'package:flutter/material.dart';

/// Premium glass-like refraction transition inspired by modern OS design (Apple/Nothing)
Widget atamiTransitionBuilder(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  // Duration of the route transition is usually handled by the PageRoute.
  // We'll map the overall animation (0.0 to 1.0) into specific curves.

  // 1. Fade: 0 -> 100%
  final fadeAnimation = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
  );

  // 2. Scale: 0.985 -> 1.0
  final scaleAnimation = Tween<double>(begin: 0.985, end: 1.0).animate(
    CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    ),
  );

  // 3. Blur/Distortion: peaks early in the animation then fades out
  // The distortion should only exist for about 150-200ms of the ~300ms total transition.
  // We'll use a sine curve to ramp it up and down.

  // Invert the blur for the second half of the interval so it drops back to 0
  return AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      // Calculate a bell curve for the blur (0 -> 4 -> 0)
      double currentBlur = 0.0;
      if (animation.value < 0.3) {
        currentBlur = (animation.value / 0.3) * 4.0;
      } else if (animation.value < 0.7) {
        currentBlur = (1.0 - ((animation.value - 0.3) / 0.4)) * 4.0;
      }

      return FadeTransition(
        opacity: fadeAnimation,
        child: ScaleTransition(
          scale: scaleAnimation,
          child: currentBlur > 0
              ? ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: currentBlur,
                    sigmaY: currentBlur * 1.5, // Slight directional warp for refraction feel
                  ),
                  child: child,
                )
              : child,
        ),
      );
    },
    child: child,
  );
}
