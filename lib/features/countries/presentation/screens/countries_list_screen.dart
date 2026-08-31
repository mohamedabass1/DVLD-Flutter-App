import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../application/providers/countries_provider.dart';

/// Simple reference list — mainly useful as a lookup/browse screen since
/// Countries are primarily consumed as a Dropdown inside the People form.
class CountriesListScreen extends ConsumerStatefulWidget {
  const CountriesListScreen({super.key});

  @override
  ConsumerState<CountriesListScreen> createState() =>
      _CountriesListScreenState();
}

class _CountriesListScreenState extends ConsumerState<CountriesListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final countriesAsync = ref.watch(countriesListProvider);

    return AppScaffold(
      title: 'الدول',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: AppSearchField(
              controller: _searchController,
              hint: 'ابحث عن دولة...',
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: countriesAsync.when(
              loading: () => const SkeletonListView(),
              error: (err, __) => ErrorView(
                message: err.toString(),
                onRetry: () => ref.invalidate(countriesListProvider),
              ),
              data: (countries) {
                final filtered = _query.isEmpty
                    ? countries
                    : countries
                        .where((c) => c.countryName
                            .toLowerCase()
                            .contains(_query.toLowerCase()))
                        .toList();

                if (filtered.isEmpty) {
                  return EmptyView(
                    title: _query.isEmpty ? 'لا توجد دول مسجّلة' : 'لا توجد نتائج',
                    message: _query.isEmpty ? '' : 'جرّب كلمة بحث مختلفة.',
                    icon: _query.isEmpty ? Icons.public_off : Icons.search_off,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(countriesListProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final c = filtered[index];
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
                              child: const Icon(Icons.public,
                                  color: AppColors.primary, size: 20),
                            ),
                            title: Text(c.countryName,
                                style: Theme.of(context).textTheme.titleMedium),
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
