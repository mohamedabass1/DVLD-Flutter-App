import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/detail_hero.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/info_section.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../application/providers/users_provider.dart';

class UserDetailsScreen extends ConsumerStatefulWidget {
  final int userId;
  const UserDetailsScreen({super.key, required this.userId});

  @override
  ConsumerState<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends ConsumerState<UserDetailsScreen> {
  bool _isBusy = false;

  Future<void> _toggleActive(bool currentlyActive) async {
    setState(() => _isBusy = true);
    final notifier = ref.read(usersMutationProvider.notifier);
    final result = currentlyActive
        ? await notifier.deactivate(widget.userId)
        : await notifier.activate(widget.userId);
    if (!mounted) return;
    setState(() => _isBusy = false);

    result.when(
      success: (_) => AppSnackbar.success(
          context, currentlyActive ? 'تم تعطيل المستخدم' : 'تم تفعيل المستخدم'),
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  Future<void> _delete() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'حذف المستخدم',
      message: 'هل أنت متأكد من حذف هذا المستخدم؟',
      confirmLabel: 'حذف',
      confirmColor: AppColors.error,
      icon: Icons.delete_outline,
    );
    if (!confirmed) return;

    final result =
        await ref.read(usersMutationProvider.notifier).delete(widget.userId);
    if (!mounted) return;

    result.when(
      success: (_) {
        AppSnackbar.success(context, 'تم حذف المستخدم');
        context.pop();
      },
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userByIdProvider(widget.userId));
    final user = userAsync.valueOrNull;

    return AppScaffold(
      title: 'تفاصيل المستخدم',
      showBottomNav: false,
      actions: [
        IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'تعديل',
            onPressed: () => context.push('/users/${widget.userId}/edit')),
        IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'حذف',
            onPressed: _delete),
      ],
      bottomBar: user == null
          ? null
          : AppBottomActionBar(
              children: [
                AppButton(
                  label: user.isActive ? 'تعطيل الحساب' : 'تفعيل الحساب',
                  icon: user.isActive ? Icons.block : Icons.check_circle_outline,
                  color: user.isActive ? AppColors.error : AppColors.success,
                  isLoading: _isBusy,
                  onPressed: () => _toggleActive(user.isActive),
                ),
                AppButton(
                  label: 'كلمة المرور',
                  icon: Icons.password,
                  outlined: true,
                  onPressed: () =>
                      context.push('/users/${widget.userId}/change-password'),
                ),
              ],
            ),
      body: userAsync.when(
        loading: () => const SkeletonDetail(),
        error: (err, __) => ErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(userByIdProvider(widget.userId))),
        data: (user) {
          return ListView(
            padding: AppSpacing.screen,
            children: [
              DetailHero(
                name: user.fullName,
                subtitle: '@${user.username}',
                fallbackIcon: Icons.admin_panel_settings,
                badge: StatusBadge(
                  label: user.isActive ? 'مفعّل' : 'معطّل',
                  color: user.isActive ? AppColors.success : AppColors.error,
                  onDark: true,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              InfoSection(
                rows: [
                  InfoRow(
                      icon: Icons.alternate_email,
                      label: 'اسم المستخدم',
                      value: user.username),
                  InfoRow(
                      icon: user.isActive
                          ? Icons.check_circle_outline
                          : Icons.block,
                      iconColor:
                          user.isActive ? AppColors.success : AppColors.error,
                      iconBg:
                          user.isActive ? AppColors.successBg : AppColors.errorBg,
                      label: 'حالة الحساب',
                      value: user.isActive ? 'مفعّل' : 'معطّل'),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
