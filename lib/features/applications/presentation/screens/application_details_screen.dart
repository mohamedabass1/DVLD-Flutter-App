import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/info_section.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../shared/enums/application_status.dart';
import '../../application/providers/applications_provider.dart';

class ApplicationDetailsScreen extends ConsumerStatefulWidget {
  final int applicationId;
  const ApplicationDetailsScreen({super.key, required this.applicationId});

  @override
  ConsumerState<ApplicationDetailsScreen> createState() =>
      _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState
    extends ConsumerState<ApplicationDetailsScreen> {
  bool _isApproving = false;
  bool _isRejecting = false;

  Future<void> _approve() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'الموافقة على الطلب',
      message: 'هل تريد الموافقة على هذا الطلب؟',
      confirmLabel: 'موافقة',
      confirmColor: AppColors.success,
      icon: Icons.check_circle_outline,
    );
    if (!confirmed) return;

    setState(() => _isApproving = true);
    final result = await ref
        .read(applicationsMutationProvider.notifier)
        .approve(widget.applicationId);
    if (!mounted) return;
    setState(() => _isApproving = false);

    result.when(
      success: (_) => AppSnackbar.success(context, 'تمت الموافقة على الطلب'),
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  Future<void> _reject() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'رفض الطلب',
      message: 'هل تريد رفض هذا الطلب؟',
      confirmLabel: 'رفض',
      confirmColor: AppColors.error,
      icon: Icons.cancel_outlined,
    );
    if (!confirmed) return;

    setState(() => _isRejecting = true);
    final result = await ref
        .read(applicationsMutationProvider.notifier)
        .reject(widget.applicationId);
    if (!mounted) return;
    setState(() => _isRejecting = false);

    result.when(
      success: (_) => AppSnackbar.success(context, 'تم رفض الطلب'),
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final applicationAsync =
        ref.watch(applicationByIdProvider(widget.applicationId));
    final app = applicationAsync.valueOrNull;

    return AppScaffold(
      title: 'تفاصيل الطلب',
      showBottomNav: false,
      bottomBar: _buildActionBar(app),
      body: applicationAsync.when(
        loading: () => const SkeletonDetail(),
        error: (err, __) => ErrorView(
          message: err.toString(),
          onRetry: () =>
              ref.invalidate(applicationByIdProvider(widget.applicationId)),
        ),
        data: (app) {
          return ListView(
            padding: AppSpacing.screen,
            children: [
              _HeaderCard(
                name: app.applicantName,
                id: app.applicationId,
                statusLabel: app.status.labelAr,
                statusColor: app.status.color,
              ),
              const SizedBox(height: AppSpacing.lg),
              InfoSection(
                rows: [
                  InfoRow(
                      icon: Icons.category_outlined,
                      label: 'فئة الرخصة',
                      value: app.licenseClassName),
                  InfoRow(
                      icon: Icons.event,
                      label: 'تاريخ الطلب',
                      value: DateFormatter.display(app.applicationDate)),
                  InfoRow(
                      icon: Icons.payments_outlined,
                      iconColor: AppColors.secondaryDark,
                      iconBg: AppColors.secondarySoft,
                      label: 'الرسوم',
                      value: '${app.applicationFees.toStringAsFixed(0)} ريال'),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget? _buildActionBar(dynamic app) {
    if (app == null) return null;
    if (app.status == ApplicationStatus.pending) {
      return AppBottomActionBar(
        children: [
          AppButton(
            label: 'موافقة',
            icon: Icons.check_circle_outline,
            color: AppColors.success,
            isLoading: _isApproving,
            onPressed: _approve,
          ),
          AppButton(
            label: 'رفض',
            icon: Icons.cancel_outlined,
            outlined: true,
            color: AppColors.error,
            isLoading: _isRejecting,
            onPressed: _reject,
          ),
        ],
      );
    }
    if (app.status == ApplicationStatus.approved) {
      return AppBottomActionBar(
        children: [
          AppButton(
            label: 'إصدار رخصة',
            icon: Icons.badge_outlined,
            onPressed: () =>
                context.push('/licenses/issue/${widget.applicationId}'),
          ),
        ],
      );
    }
    return null;
  }
}

class _HeaderCard extends StatelessWidget {
  final String name;
  final int id;
  final String statusLabel;
  final Color statusColor;

  const _HeaderCard({
    required this.name,
    required this.id,
    required this.statusLabel,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: statusColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(name,
                              style: Theme.of(context).textTheme.titleLarge),
                        ),
                        StatusBadge(label: statusLabel, color: statusColor),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('طلب رقم #$id',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
