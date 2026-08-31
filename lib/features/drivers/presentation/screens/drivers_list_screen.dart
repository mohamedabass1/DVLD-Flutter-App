import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../application/providers/drivers_provider.dart';

class DriversListScreen extends ConsumerStatefulWidget {
  const DriversListScreen({super.key});

  @override
  ConsumerState<DriversListScreen> createState() => _DriversListScreenState();
}

class _DriversListScreenState extends ConsumerState<DriversListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final driversAsync = ref.watch(driversListProvider);

    return AppScaffold(
      title: 'السائقون',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: AppSearchField(
              controller: _searchController,
              hint: 'ابحث عن سائق بالاسم...',
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: driversAsync.when(
              loading: () => const SkeletonListView(),
              error: (err, __) => ErrorView(
                message: err.toString(),
                onRetry: () => ref.read(driversListProvider.notifier).refresh(),
              ),
              data: (drivers) {
                final filtered = _query.isEmpty
                    ? drivers
                    : drivers
                        .where((d) => d.fullName
                            .toLowerCase()
                            .contains(_query.toLowerCase()))
                        .toList();

                if (filtered.isEmpty) {
                  return EmptyView(
                    title: _query.isEmpty ? 'لا يوجد سائقون بعد' : 'لا توجد نتائج',
                    message: _query.isEmpty
                        ? 'يظهر السائقون هنا بعد إصدار أول رخصة.'
                        : 'جرّب كلمة بحث مختلفة.',
                    icon: _query.isEmpty
                        ? Icons.drive_eta_outlined
                        : Icons.search_off,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(driversListProvider.notifier).refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final driver = filtered[index];
                      return FadeSlideIn(
                        index: index,
                        child: Card(
                          child: ListTile(
                            onTap: () =>
                                context.push('/drivers/${driver.driverId}'),
                            leading: NetworkImageWidget(
                              imagePath: driver.imagePath,
                              name: driver.fullName,
                              size: 46,
                              heroTag: 'driver-${driver.driverId}',
                            ),
                            title: Text(driver.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium),
                            subtitle: Text('سائق رقم #${driver.driverId}'),
                            trailing: const Icon(Icons.chevron_left,
                                color: AppColors.textTertiary),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
