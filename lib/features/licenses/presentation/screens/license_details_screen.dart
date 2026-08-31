import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/detail_hero.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/info_section.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../application/providers/licenses_provider.dart';

class LicenseDetailsScreen extends ConsumerStatefulWidget {
  final int licenseId;
  const LicenseDetailsScreen({super.key, required this.licenseId});

  @override
  ConsumerState<LicenseDetailsScreen> createState() =>
      _LicenseDetailsScreenState();
}

class _LicenseDetailsScreenState extends ConsumerState<LicenseDetailsScreen> {
  bool _isDeactivating = false;

  Future<void> _deactivate() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'إلغاء تفعيل الرخصة',
      message: 'هل تريد إلغاء تفعيل هذه الرخصة؟',
      confirmLabel: 'إلغاء التفعيل',
      confirmColor: AppColors.error,
      icon: Icons.block,
    );
    if (!confirmed) return;

    setState(() => _isDeactivating = true);
    final result = await ref
        .read(licensesMutationProvider.notifier)
        .deactivate(widget.licenseId);
    if (!mounted) return;
    setState(() => _isDeactivating = false);

    result.when(
      success: (_) => AppSnackbar.success(context, 'تم إلغاء تفعيل الرخصة'),
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final licenseAsync = ref.watch(licenseByIdProvider(widget.licenseId));
    final license = licenseAsync.valueOrNull;
    final showDeactivate = license != null && license.isActive;

    return AppScaffold(
      title: 'تفاصيل الرخصة',
      showBottomNav: false,
      bottomBar: showDeactivate
          ? AppBottomActionBar(
              children: [
                AppButton(
                  label: 'إلغاء التفعيل',
                  icon: Icons.block,
                  outlined: true,
                  color: AppColors.error,
                  isLoading: _isDeactivating,
                  onPressed: _deactivate,
                ),
              ],
            )
          : null,
      body: licenseAsync.when(
        loading: () => const SkeletonDetail(),
        error: (err, __) => ErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(licenseByIdProvider(widget.licenseId)),
        ),
        data: (license) {
          return ListView(
            padding: AppSpacing.screen,
            children: [
              DetailHero(
                imagePath: license.imagePath,
                name: license.driverName,
                subtitle: 'رقم الرخصة: ${license.licenseNo}',
                heroTag: 'license-${widget.licenseId}',
                badge: StatusBadge(
                  label: license.isActive ? 'فعّالة' : 'غير فعّالة',
                  color: license.isActive ? AppColors.success : AppColors.error,
                  onDark: true,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              InfoSection(
                rows: [
                  InfoRow(
                      icon: Icons.category_outlined,
                      label: 'الفئة',
                      value: license.licenseClass),
                  InfoRow(
                      icon: Icons.event_available,
                      label: 'تاريخ الإصدار',
                      value: DateFormatter.display(license.issueDate)),
                  InfoRow(
                      icon: Icons.event_busy,
                      label: 'تاريخ الانتهاء',
                      value: DateFormatter.display(license.expirationDate)),
                  InfoRow(
                      icon: license.isActive
                          ? Icons.verified_outlined
                          : Icons.cancel_outlined,
                      iconColor:
                          license.isActive ? AppColors.success : AppColors.error,
                      iconBg: license.isActive
                          ? AppColors.successBg
                          : AppColors.errorBg,
                      label: 'الحالة',
                      value: license.isActive ? 'فعّالة' : 'غير فعّالة'),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
