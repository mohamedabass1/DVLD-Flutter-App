import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Lightweight entrance animation for list items: a subtle fade + upward
/// slide. The duration is nudged by [index] so items cascade in rather than
/// appearing all at once. Runs once when the item first builds.
class FadeSlideIn extends StatelessWidget {
  final int index;
  final Widget child;

  const FadeSlideIn({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final delayFactor = (index % 8);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.medium + Duration(milliseconds: delayFactor * 40),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 14),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
