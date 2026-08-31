import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'network_image_widget.dart';

/// Gradient "hero" header shown at the top of every detail screen: a framed
/// avatar (photo or fallback icon), the entity's name, an optional subtitle,
/// and an optional status badge. Supply a [heroTag] matching the originating
/// list row to animate the avatar across the transition.
class DetailHero extends StatelessWidget {
  final String? imagePath;
  final String name;
  final String? subtitle;
  final Widget? badge;
  final IconData fallbackIcon;
  final Object? heroTag;

  const DetailHero({
    super.key,
    required this.name,
    this.imagePath,
    this.subtitle,
    this.badge,
    this.fallbackIcon = Icons.person,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null && imagePath!.trim().isNotEmpty;
    Widget avatar = Container(
      width: 92,
      height: 92,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 3),
      ),
      child: hasImage
          ? NetworkImageWidget(imagePath: imagePath, size: 84)
          : Icon(fallbackIcon, size: 44, color: AppColors.primary),
    );
    if (heroTag != null) {
      avatar = Hero(tag: heroTag!, child: avatar);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: AppRadius.rXl,
        boxShadow: AppShadows.e2,
      ),
      child: Column(
        children: [
          avatar,
          const SizedBox(height: AppSpacing.md),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8), fontSize: 12.5),
            ),
          ],
          if (badge != null) ...[
            const SizedBox(height: AppSpacing.md),
            badge!,
          ],
        ],
      ),
    );
  }
}
