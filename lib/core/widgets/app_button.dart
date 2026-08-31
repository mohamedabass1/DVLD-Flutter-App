import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Standard action button with a built-in per-button loading state and light
/// haptic feedback. Supports filled (default), tonal, and outlined variants,
/// an optional leading icon, and a custom accent color. Full-width by default;
/// pass `expand: false` for an intrinsic-width button.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool outlined;
  final bool tonal;
  final Color? color;
  final bool expand;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.outlined = false,
    this.tonal = false,
    this.color,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final VoidCallback? effectiveOnPressed =
        (isLoading || onPressed == null) ? null : _handlePress;

    final spinnerColor =
        outlined || tonal ? (color ?? Theme.of(context).colorScheme.primary) : Colors.white;

    final Widget child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: spinnerColor),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    Widget button;
    if (outlined) {
      button = OutlinedButton(
        onPressed: effectiveOnPressed,
        style: color != null
            ? OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color!, width: 1.5),
              )
            : null,
        child: child,
      );
    } else if (tonal) {
      button = FilledButton.tonal(onPressed: effectiveOnPressed, child: child);
    } else {
      button = ElevatedButton(
        onPressed: effectiveOnPressed,
        style: color != null
            ? ElevatedButton.styleFrom(backgroundColor: color)
            : null,
        child: child,
      );
    }

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  void _handlePress() {
    HapticFeedback.lightImpact();
    onPressed!();
  }
}
