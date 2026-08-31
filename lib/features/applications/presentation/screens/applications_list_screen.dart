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
import '../../application/providers/applications_provider.dart';
import '../widgets/application_card.dart';

class ApplicationsListScreen extends ConsumerStatefulWidget {
  const ApplicationsListScreen({super.key});

  @override
  ConsumerState<ApplicationsListScreen> createState() =>
      _ApplicationsListScreenState();
}

class _ApplicationsListScreenState extends ConsumerState<ApplicationsListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const _filters = [
    ApplicationsFilter.all,
    ApplicationsFilter.pending,
    ApplicationsFilter.approved,
    ApplicationsFilter.rejected,
  ];
  static const _labels = ['الكل', 'معلّقة', 'موافق عليها', 'مرفوضة'];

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
      title: 'الطلبات',
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/applications/new'),
        tooltip: 'طلب جديد',
        child: const Icon(Icons.add),
      ),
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
        children: _filters.map((filter) => _ApplicationsTab(filter: filter)).toList(),
      ),
    );
  }
}

class _ApplicationsTab extends ConsumerWidget {
  final ApplicationsFilter filter;
  const _ApplicationsTab({required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicationsAsync = ref.watch(applicationsListProvider(filter));

    return applicationsAsync.when(
      loading: () => const SkeletonListView(),
      error: (err, __) => ErrorView(
        message: err.toString(),
        onRetry: () =>
            ref.read(applicationsListProvider(filter).notifier).refresh(),
      ),
      data: (applications) {
        if (applications.isEmpty) {
          return const EmptyView(
              message: 'لا توجد طلبات في هذا القسم',
              icon: Icons.description_outlined);
        }
        return RefreshIndicator(
          onRefresh: () =>
              ref.read(applicationsListProvider(filter).notifier).refresh(),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 96),
            itemCount: applications.length,
            itemBuilder: (context, index) {
              final app = applications[index];
              return FadeSlideIn(
                index: index,
                child: ApplicationCard(
                  application: app,
                  onTap: () => context.push('/applications/${app.applicationId}'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
