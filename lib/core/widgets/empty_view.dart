import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Shown when a list/AsyncValue resolves successfully but with zero items.
/// A tinted icon + headline (+ optional supporting body and CTA) reads as a
/// friendly "nothing here yet" rather than an empty void.
class EmptyView extends StatelessWidget {
  final String message;
  final String? title;
  final IconData icon;
  final Widget? action;

  const EmptyView({
    super.key,
    this.message = 'لا توجد بيانات لعرضها',
    this.title,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headline = title ?? message;
    final body = title == null ? null : message;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: const BoxDecoration(
                  color: AppColors.surfaceHigh, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: AppColors.primaryLight),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(headline,
                textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            if (body != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
