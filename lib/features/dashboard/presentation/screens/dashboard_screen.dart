import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/application/providers/auth_provider.dart';
import '../../application/providers/dashboard_provider.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير';
    return 'مساء الخير';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatisticsProvider);
    final recentAppsAsync = ref.watch(recentApplicationsProvider);
    final recentLicensesAsync = ref.watch(recentLicensesProvider);
    final session = ref.watch(authProvider).valueOrNull;

    return AppScaffold(
      title: 'لوحة التحكم',
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(dashboardStatisticsProvider);
          ref.invalidate(recentApplicationsProvider);
          ref.invalidate(recentLicensesProvider);
        },
        child: ListView(
          padding: AppSpacing.screen,
          children: [
            _GreetingBanner(greeting: _greeting, name: session?.fullName),
            const SizedBox(height: AppSpacing.xl),
            statsAsync.when(
              loading: _statsSkeleton,
              error: (err, __) => ErrorView(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(dashboardStatisticsProvider)),
              data: (stats) => GridView.count(
                crossAxisCount:
                    MediaQuery.of(context).size.width > 700 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.15,
                children: [
                  StatCard(
                      label: 'الأشخاص',
                      value: stats.totalPeople,
                      icon: Icons.people_outline,
                      color: AppColors.info,
                      onTap: () => context.go('/people')),
                  StatCard(
                      label: 'السائقون',
                      value: stats.totalDrivers,
                      icon: Icons.drive_eta_outlined,
                      color: AppColors.primary,
                      onTap: () => context.go('/drivers')),
                  StatCard(
                      label: 'الطلبات المعلّقة',
                      value: stats.pendingApplications,
                      icon: Icons.hourglass_empty,
                      color: AppColors.warning,
                      onTap: () => context.go('/applications')),
                  StatCard(
                      label: 'الرخص الفعّالة',
                      value: stats.activeLicenses,
                      icon: Icons.badge_outlined,
                      color: AppColors.success,
                      onTap: () => context.go('/licenses')),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(
                title: 'أحدث الطلبات',
                onSeeAll: () => context.go('/applications')),
            recentAppsAsync.when(
              loading: () => const _RecentSkeleton(),
              error: (err, __) => ErrorView(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(recentApplicationsProvider)),
              data: (apps) {
                if (apps.isEmpty) {
                  return const EmptyView(
                      message: 'لا توجد طلبات حديثة',
                      icon: Icons.description_outlined);
                }
                return Column(
                  children: apps
                      .map((a) => _RecentTile(
                            name: a.applicantName,
                            subtitle: a.licenseClassName,
                            badge: StatusBadge(
                                label: a.status.labelAr, color: a.status.color),
                            onTap: () =>
                                context.push('/applications/${a.applicationId}'),
                          ))
                      .toList(),
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(
                title: 'أحدث الرخص', onSeeAll: () => context.go('/licenses')),
            recentLicensesAsync.when(
              loading: () => const _RecentSkeleton(),
              error: (err, __) => ErrorView(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(recentLicensesProvider)),
              data: (licenses) {
                if (licenses.isEmpty) {
                  return const EmptyView(
                      message: 'لا توجد رخص حديثة', icon: Icons.badge_outlined);
                }
                return Column(
                  children: licenses
                      .map((l) => _RecentTile(
                            name: l.driverName,
                            imagePath: l.imagePath,
                            subtitle: '${l.licenseClass} · ${l.licenseNo}',
                            badge: StatusBadge(
                              label: l.isActive ? 'فعّالة' : 'غير فعّالة',
                              color:
                                  l.isActive ? AppColors.success : AppColors.error,
                            ),
                            onTap: () => context.push('/licenses/${l.licenseId}'),
                          ))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _statsSkeleton() {
    return Shimmer(
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.15,
        children: const [
          SkeletonBox(radius: AppRadius.rLg),
          SkeletonBox(radius: AppRadius.rLg),
          SkeletonBox(radius: AppRadius.rLg),
          SkeletonBox(radius: AppRadius.rLg),
        ],
      ),
    );
  }
}

/// Dashboard greeting banner: gradient identity block + quick-action shortcuts.
class _GreetingBanner extends StatelessWidget {
  final String greeting;
  final String? name;
  const _GreetingBanner({required this.greeting, this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: AppRadius.rXl,
        boxShadow: AppShadows.e2,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$greeting 👋',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12.5)),
                    const SizedBox(height: 2),
                    Text(name ?? 'المستخدم',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Row(
            children: [
              _QuickAction(
                  icon: Icons.person_add_alt_1,
                  label: 'شخص جديد',
                  route: '/people/new'),
              SizedBox(width: AppSpacing.sm),
              _QuickAction(
                  icon: Icons.post_add,
                  label: 'طلب جديد',
                  route: '/applications/new'),
              SizedBox(width: AppSpacing.sm),
              _QuickAction(
                  icon: Icons.badge_outlined,
                  label: 'الرخص',
                  route: '/licenses'),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  const _QuickAction(
      {required this.icon, required this.label, required this.route});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: AppRadius.rMd,
        child: InkWell(
          borderRadius: AppRadius.rMd,
          onTap: () => context.push(route),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: AppRadius.rMd,
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Column(
              children: [
                Icon(icon, color: Colors.white, size: 22),
                const SizedBox(height: 5),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  final String name;
  final String subtitle;
  final Widget badge;
  final VoidCallback onTap;
  final String? imagePath;

  const _RecentTile({
    required this.name,
    required this.subtitle,
    required this.badge,
    required this.onTap,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: 4),
        leading: NetworkImageWidget(imagePath: imagePath, name: name, size: 44),
        title: Text(name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: badge,
      ),
    );
  }
}

class _RecentSkeleton extends StatelessWidget {
  const _RecentSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  const SkeletonBox(width: 44, height: 44, radius: AppRadius.rPill),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 150 - i * 20, height: 12),
                        const SizedBox(height: 7),
                        const SkeletonBox(width: 100, height: 10),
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
