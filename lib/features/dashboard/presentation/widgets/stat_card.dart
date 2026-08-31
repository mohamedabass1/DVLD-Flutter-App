import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pressable_scale.dart';

/// Dashboard metric tile: a colored icon chip, a large tabular-figure number,
/// a label, and a leading accent bar. Tappable so each metric can deep-link
/// into its corresponding (optionally filtered) list.
class StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final formatted = NumberFormat.decimalPattern('en_US').format(value);

    final content = Stack(
      children: [
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          child: Container(width: 4, color: color),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: AppRadius.rSm,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: AppSpacing.md),
              // scaleDown keeps very large counts (or large font scales) from
              // overflowing the fixed-ratio tile.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(formatted, maxLines: 1, style: AppTextStyles.statNumber),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );

    final card = Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rLg,
        border: Border.all(color: AppColors.hairline),
        boxShadow: AppShadows.e1,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.rLg,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onTap!();
                  },
            child: content,
          ),
        ),
      ),
    );

    // One clean node for screen readers ("42, الأشخاص") instead of two.
    return Semantics(
      container: true,
      button: onTap != null,
      label: '$formatted، $label',
      child: ExcludeSemantics(
        child: onTap == null ? card : PressableScale(child: card),
      ),
    );
  }
}
