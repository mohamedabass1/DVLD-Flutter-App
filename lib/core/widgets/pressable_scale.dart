import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Wraps [child] with a subtle press-down scale for tactile feedback on
/// card-like tap targets (stat tiles, quick actions).
///
/// It uses a [Listener] rather than a GestureDetector, so it never competes in
/// the gesture arena — any `InkWell`/`onTap` inside still fires normally and
/// keeps its ripple. The scale is purely a visual accent.
class PressableScale extends StatefulWidget {
  final Widget child;
  final double pressedScale;

  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.97,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (mounted && _pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: AppDurations.fast,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
