import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// A moving-highlight shimmer used by skeleton placeholders. Wrap any tree of
/// solid [SkeletonBox]es in a [Shimmer] to animate them.
class Shimmer extends StatefulWidget {
  final Widget child;
  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [
                Color(0xFFE6E8F2),
                Color(0xFFF5F6FC),
                Color(0xFFE6E8F2),
              ],
              stops: const [0.35, 0.5, 0.65],
              transform:
                  _SlideTransform(_controller.value * 3 - 1),
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

class _SlideTransform extends GradientTransform {
  final double slidePercent;
  const _SlideTransform(this.slidePercent);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0, 0);
  }
}

/// A single solid placeholder block. Its color is what the [Shimmer] paints
/// its highlight over.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final BorderRadiusGeometry radius;

  const SkeletonBox({
    super.key,
    this.width,
    this.height = 12,
    this.radius = AppRadius.rSm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE6E8F2),
        borderRadius: radius,
      ),
    );
  }
}

/// Full-list loading placeholder that mirrors the real list layout (search
/// pill + rows) so the transition to loaded content feels instant.
class SkeletonListView extends StatelessWidget {
  final int count;
  final bool withSearch;
  const SkeletonListView({super.key, this.count = 7, this.withSearch = false});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        padding: AppSpacing.screen,
        children: [
          if (withSearch) ...[
            const SkeletonBox(height: 44, radius: AppRadius.rPill),
            const SizedBox(height: AppSpacing.md),
          ],
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                children: [
                  const SkeletonBox(
                      width: 46, height: 46, radius: AppRadius.rPill),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 160 - (i % 3) * 24, height: 12),
                        const SizedBox(height: 8),
                        SkeletonBox(width: 110 + (i % 2) * 30, height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Detail-screen loading placeholder: hero block + a few info rows.
class SkeletonDetail extends StatelessWidget {
  const SkeletonDetail({super.key});
  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        padding: AppSpacing.screen,
        children: [
          const SkeletonBox(height: 150, radius: AppRadius.rXl),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < 4; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                children: [
                  const SkeletonBox(width: 34, height: 34, radius: AppRadius.rSm),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SkeletonBox(width: 90, height: 9),
                        const SizedBox(height: 7),
                        SkeletonBox(width: 150 + (i % 2) * 40, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Form-screen loading placeholder: an optional avatar circle plus a stack of
/// field-shaped boxes and a button, so switching to the real form doesn't jump
/// the layout the way a bare centered spinner does.
class SkeletonForm extends StatelessWidget {
  final bool withAvatar;
  final int fields;

  const SkeletonForm({super.key, this.withAvatar = true, this.fields = 5});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        padding: AppSpacing.screen,
        children: [
          if (withAvatar) ...[
            const Center(
              child: SkeletonBox(width: 96, height: 96, radius: AppRadius.rPill),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          for (var i = 0; i < fields; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.lg),
              child: SkeletonBox(height: 54, radius: AppRadius.rMd),
            ),
          const SizedBox(height: AppSpacing.sm),
          const SkeletonBox(height: 52, radius: AppRadius.rMd),
        ],
      ),
    );
  }
}
