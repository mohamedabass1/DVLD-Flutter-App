import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/application/providers/auth_provider.dart';
import '../../../license_classes/application/providers/license_classes_provider.dart';
import '../../../people/application/providers/people_provider.dart';
import '../../application/providers/applications_provider.dart';

/// Create a new Application: pick an existing Person + a License Class.
/// createdByUserID comes from the currently logged-in local session.
class ApplicationCreateScreen extends ConsumerStatefulWidget {
  const ApplicationCreateScreen({super.key});

  @override
  ConsumerState<ApplicationCreateScreen> createState() =>
      _ApplicationCreateScreenState();
}

class _ApplicationCreateScreenState
    extends ConsumerState<ApplicationCreateScreen> {
  int? _personId;
  int? _licenseClassId;
  bool _isSubmitting = false;

  Future<void> _submit() async {
    final session = ref.read(authProvider).valueOrNull;
    if (session == null) return;

    if (_personId == null || _licenseClassId == null) {
      AppSnackbar.error(context, 'الرجاء اختيار الشخص وفئة الرخصة');
      return;
    }

    setState(() => _isSubmitting = true);
    final result =
        await ref.read(applicationsMutationProvider.notifier).create(
              personId: _personId!,
              licenseClassId: _licenseClassId!,
              createdByUserId: session.userId,
            );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.when(
      success: (_) {
        AppSnackbar.success(context, 'تم إنشاء الطلب بنجاح');
        context.pop();
      },
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final peopleAsync = ref.watch(peopleListProvider);
    final classesAsync = ref.watch(licenseClassesListProvider);
    final ready = peopleAsync.hasValue && classesAsync.hasValue;

    return AppScaffold(
      title: 'طلب جديد',
      showBottomNav: false,
      bottomBar: ready
          ? AppBottomActionBar(
              children: [
                AppButton(
                  label: 'إنشاء الطلب',
                  icon: Icons.check,
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            )
          : null,
      body: peopleAsync.when(
        loading: () => const LoadingView(),
        error: (err, __) => ErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(peopleListProvider)),
        data: (people) {
          return classesAsync.when(
            loading: () => const LoadingView(),
            error: (err, __) => ErrorView(
                message: err.toString(),
                onRetry: () => ref.invalidate(licenseClassesListProvider)),
            data: (classes) {
              return ListView(
                padding: AppSpacing.screenWithActionBar,
                children: [
                  Text('اختر الشخص المتقدّم وفئة الرخصة المطلوبة.',
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.lg),
                  DropdownButtonFormField<int>(
                    initialValue: _personId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                        labelText: 'الشخص المتقدّم',
                        prefixIcon: Icon(Icons.person_outline)),
                    items: people
                        .map((p) => DropdownMenuItem(
                            value: p.personId,
                            child: Text('${p.fullName} (${p.nationalNo})')))
                        .toList(),
                    onChanged: (v) => setState(() => _personId = v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<int>(
                    initialValue: _licenseClassId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                        labelText: 'فئة الرخصة',
                        prefixIcon: Icon(Icons.category_outlined)),
                    items: classes
                        .map((c) => DropdownMenuItem(
                              value: c.licenseClassId,
                              child: Text(
                                  '${c.className} — ${c.fees.toStringAsFixed(0)} ريال'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _licenseClassId = v),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
