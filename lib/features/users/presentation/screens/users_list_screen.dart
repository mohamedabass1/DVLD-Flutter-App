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
import '../../../../core/widgets/status_badge.dart';
import '../../application/providers/users_provider.dart';

class UsersListScreen extends ConsumerStatefulWidget {
  const UsersListScreen({super.key});

  @override
  ConsumerState<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends ConsumerState<UsersListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersListProvider);

    return AppScaffold(
      title: 'المستخدمون',
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/users/new'),
        tooltip: 'مستخدم جديد',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: AppSearchField(
              controller: _searchController,
              hint: 'ابحث بالاسم أو اسم المستخدم...',
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: usersAsync.when(
              loading: () => const SkeletonListView(),
              error: (err, __) => ErrorView(
                  message: err.toString(),
                  onRetry: () => ref.read(usersListProvider.notifier).refresh()),
              data: (users) {
                final filtered = _query.isEmpty
                    ? users
                    : users
                        .where((u) =>
                            u.fullName
                                .toLowerCase()
                                .contains(_query.toLowerCase()) ||
                            u.username
                                .toLowerCase()
                                .contains(_query.toLowerCase()))
                        .toList();

                if (filtered.isEmpty) {
                  return EmptyView(
                    title:
                        _query.isEmpty ? 'لا يوجد مستخدمون بعد' : 'لا توجد نتائج',
                    message: _query.isEmpty
                        ? 'أضِف أول حساب مستخدم للنظام.'
                        : 'جرّب كلمة بحث مختلفة.',
                    icon: _query.isEmpty
                        ? Icons.people_alt_outlined
                        : Icons.search_off,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(usersListProvider.notifier).refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, 96),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final user = filtered[index];
                      return FadeSlideIn(
                        index: index,
                        child: Card(
                          child: ListTile(
                            onTap: () => context.push('/users/${user.userId}'),
                            leading: NetworkImageWidget(
                                imagePath: null, name: user.fullName, size: 46),
                            title: Text(user.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium),
                            subtitle: Text('@${user.username}'),
                            trailing: StatusBadge(
                              label: user.isActive ? 'مفعّل' : 'معطّل',
                              color: user.isActive
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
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
