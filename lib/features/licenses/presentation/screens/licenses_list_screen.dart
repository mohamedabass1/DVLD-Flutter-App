import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../application/providers/licenses_provider.dart';
import '../widgets/license_card.dart';

class LicensesListScreen extends ConsumerStatefulWidget {
  const LicensesListScreen({super.key});

  @override
  ConsumerState<LicensesListScreen> createState() => _LicensesListScreenState();
}

class _LicensesListScreenState extends ConsumerState<LicensesListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  static const _filters = [
    LicensesFilter.all,
    LicensesFilter.active,
    LicensesFilter.inactive
  ];
  static const _labels = ['الكل', 'الفعّالة', 'غير الفعّالة'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _filters.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'الرخص',
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.symmetric(vertical: 7),
            indicator: const BoxDecoration(
                color: Colors.white, borderRadius: AppRadius.rPill),
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
            labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            tabs: _labels.map((l) => Tab(text: l)).toList(),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _filters.map((f) => _LicensesTab(filter: f)).toList(),
      ),
    );
  }
}

class _LicensesTab extends ConsumerWidget {
  final LicensesFilter filter;
  const _LicensesTab({required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final licensesAsync = ref.watch(licensesListProvider(filter));

    return licensesAsync.when(
      loading: () => const SkeletonListView(),
      error: (err, __) => ErrorView(
        message: err.toString(),
        onRetry: () => ref.read(licensesListProvider(filter).notifier).refresh(),
      ),
      data: (licenses) {
        if (licenses.isEmpty) {
          return const EmptyView(
              message: 'لا توجد رخص في هذا القسم', icon: Icons.badge_outlined);
        }
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(licensesListProvider(filter).notifier).refresh(),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
            itemCount: licenses.length,
            itemBuilder: (context, index) {
              final license = licenses[index];
              return FadeSlideIn(
                index: index,
                child: LicenseCard(
                    license: license,
                    onTap: () => context.push('/licenses/${license.licenseId}')),
              );
            },
          ),
        );
      },
    );
  }
}
