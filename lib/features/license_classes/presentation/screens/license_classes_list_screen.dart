import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../application/providers/license_classes_provider.dart';

class LicenseClassesListScreen extends ConsumerWidget {
  const LicenseClassesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(licenseClassesListProvider);

    return AppScaffold(
      title: 'فئات الرخص',
      body: classesAsync.when(
        loading: () => const SkeletonListView(),
        error: (err, __) => ErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(licenseClassesListProvider),
        ),
        data: (classes) {
          if (classes.isEmpty) {
            return const EmptyView(
                message: 'لا توجد فئات رخص مسجّلة',
                icon: Icons.category_outlined);
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(licenseClassesListProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: classes.length,
              itemBuilder: (context, index) {
                final c = classes[index];
                return FadeSlideIn(
                  index: index,
                  child: Card(
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                            color: AppColors.surfaceHigh,
                            borderRadius: AppRadius.rSm),
                        child: const Icon(Icons.two_wheeler,
                            color: AppColors.primary, size: 20),
                      ),
                      title: Text(c.className,
                          style: Theme.of(context).textTheme.titleMedium),
                      subtitle: Text(c.description ?? 'بدون وصف',
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${c.fees.toStringAsFixed(0)} ريال',
                              style: Theme.of(context).textTheme.titleSmall),
                          const SizedBox(height: 2),
                          Text('${c.validityYears} سنة',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
