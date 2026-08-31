import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Small soft-container pill with a status dot, used to display
/// application/license status. The [color] drives both the dot and the text;
/// the background is a low-opacity tint of it.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  /// When placed on a dark/gradient surface (e.g. a detail hero), use a
  /// frosted white background with white text so it stays legible.
  final bool onDark;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.16)
            : color.withValues(alpha: 0.12),
        borderRadius: AppRadius.rPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
                color: onDark ? Colors.white : color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: onDark ? Colors.white : color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
