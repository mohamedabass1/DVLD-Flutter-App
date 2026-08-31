import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/detail_hero.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../application/providers/drivers_provider.dart';

class DriverDetailsScreen extends ConsumerWidget {
  final int driverId;
  const DriverDetailsScreen({super.key, required this.driverId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driverAsync = ref.watch(driverByIdProvider(driverId));
    final licensesAsync = ref.watch(driverLicensesProvider(driverId));

    return AppScaffold(
      title: 'تفاصيل السائق',
      showBottomNav: false,
      body: driverAsync.when(
        loading: () => const SkeletonDetail(),
        error: (err, __) => ErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(driverByIdProvider(driverId))),
        data: (driver) {
          return ListView(
            padding: AppSpacing.screen,
            children: [
              DetailHero(
                imagePath: driver.imagePath,
                name: driver.fullName,
                subtitle: 'سائق رقم #${driver.driverId}',
                fallbackIcon: Icons.drive_eta,
                heroTag: 'driver-$driverId',
              ),
              const SizedBox(height: AppSpacing.sm),
              const SectionHeader(title: 'الرخص'),
              licensesAsync.when(
                loading: () => const _LicensesLoading(),
                error: (err, __) => ErrorView(
                  message: err.toString(),
                  onRetry: () =>
                      ref.invalidate(driverLicensesProvider(driverId)),
                ),
                data: (licenses) {
                  if (licenses.isEmpty) {
                    return const EmptyView(
                        message: 'لا توجد رخص لهذا السائق',
                        icon: Icons.badge_outlined);
                  }
                  return Column(
                    children: licenses.map((l) {
                      return Card(
                        child: ListTile(
                          onTap: () => context.push('/licenses/${l.licenseId}'),
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                                color: AppColors.surfaceHigh,
                                borderRadius: AppRadius.rMd),
                            child: const Icon(Icons.badge_outlined,
                                color: AppColors.primary),
                          ),
                          title: Text(l.licenseClass,
                              style: Theme.of(context).textTheme.titleMedium),
                          subtitle: Text('رقم ${l.licenseNo}'),
                          trailing: StatusBadge(
                            label: l.isActive ? 'فعّالة' : 'غير فعّالة',
                            color: l.isActive
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LicensesLoading extends StatelessWidget {
  const _LicensesLoading();

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        children: [
          for (var i = 0; i < 2; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  SkeletonBox(width: 44, height: 44, radius: AppRadius.rMd),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 120, height: 12),
                        SizedBox(height: 7),
                        SkeletonBox(width: 80, height: 10),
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
