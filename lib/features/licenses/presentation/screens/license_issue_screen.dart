import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../applications/application/providers/applications_provider.dart';
import '../../../auth/application/providers/auth_provider.dart';
import '../../application/providers/licenses_provider.dart';

/// Issues a License from an approved Application (POST /api/Licenses/issue).
/// Per SOP section 0.10, this creates a Driver + License on the backend.
class LicenseIssueScreen extends ConsumerStatefulWidget {
  final int applicationId;
  const LicenseIssueScreen({super.key, required this.applicationId});

  @override
  ConsumerState<LicenseIssueScreen> createState() => _LicenseIssueScreenState();
}

class _LicenseIssueScreenState extends ConsumerState<LicenseIssueScreen> {
  bool _isSubmitting = false;

  Future<void> _issue() async {
    final session = ref.read(authProvider).valueOrNull;
    if (session == null) return;

    setState(() => _isSubmitting = true);
    final result = await ref.read(licensesMutationProvider.notifier).issue(
          applicationId: widget.applicationId,
          createdByUserId: session.userId,
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.when(
      success: (license) {
        AppSnackbar.success(context, 'تم إصدار الرخصة بنجاح');
        context.pushReplacement('/licenses/${license.licenseId}');
      },
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final applicationAsync =
        ref.watch(applicationByIdProvider(widget.applicationId));

    return AppScaffold(
      title: 'إصدار رخصة',
      showBottomNav: false,
      bottomBar: applicationAsync.hasValue
          ? AppBottomActionBar(
              children: [
                AppButton(
                  label: 'إصدار الرخصة الآن',
                  icon: Icons.badge_outlined,
                  isLoading: _isSubmitting,
                  onPressed: _issue,
                ),
              ],
            )
          : null,
      body: applicationAsync.when(
        loading: () => const LoadingView(),
        error: (err, __) => ErrorView(
          message: err.toString(),
          onRetry: () =>
              ref.invalidate(applicationByIdProvider(widget.applicationId)),
        ),
        data: (app) {
          return ListView(
            padding: AppSpacing.screenWithActionBar,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: AppRadius.rLg,
                  border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_outlined,
                        color: AppColors.success),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                          'هذا الطلب موافق عليه وجاهز لإصدار الرخصة.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.primaryDark)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('تفاصيل الطلب',
                          style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Text(app.applicantName,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text(app.licenseClassName,
                          style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
