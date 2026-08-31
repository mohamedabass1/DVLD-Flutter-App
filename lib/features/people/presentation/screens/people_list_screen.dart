import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../application/providers/people_provider.dart';
import '../widgets/person_card.dart';

class PeopleListScreen extends ConsumerStatefulWidget {
  const PeopleListScreen({super.key});

  @override
  ConsumerState<PeopleListScreen> createState() => _PeopleListScreenState();
}

class _PeopleListScreenState extends ConsumerState<PeopleListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final peopleAsync = ref.watch(peopleListProvider);

    return AppScaffold(
      title: 'الأشخاص',
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/people/new'),
        tooltip: 'إضافة شخص',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: AppSearchField(
              controller: _searchController,
              hint: 'ابحث بالاسم أو الرقم الوطني...',
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: peopleAsync.when(
              loading: () => const SkeletonListView(),
              error: (err, __) => ErrorView(
                message: err.toString(),
                onRetry: () => ref.read(peopleListProvider.notifier).refresh(),
              ),
              data: (people) {
                final filtered = _query.isEmpty
                    ? people
                    : people
                        .where((p) =>
                            p.fullName
                                .toLowerCase()
                                .contains(_query.toLowerCase()) ||
                            p.nationalNo.contains(_query))
                        .toList();

                if (filtered.isEmpty) {
                  return _query.isEmpty
                      ? EmptyView(
                          title: 'لا يوجد أشخاص بعد',
                          message: 'ابدأ بإضافة أول شخص إلى النظام لعرضه هنا.',
                          icon: Icons.people_outline,
                          action: AppButton(
                            label: 'إضافة شخص',
                            icon: Icons.add,
                            expand: false,
                            onPressed: () => context.push('/people/new'),
                          ),
                        )
                      : const EmptyView(
                          title: 'لا توجد نتائج',
                          message: 'جرّب كلمة بحث مختلفة.',
                          icon: Icons.search_off,
                        );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(peopleListProvider.notifier).refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, 96),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final person = filtered[index];
                      return FadeSlideIn(
                        index: index,
                        child: PersonCard(
                          person: person,
                          onTap: () =>
                              context.push('/people/${person.personId}'),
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
