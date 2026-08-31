import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../application/providers/users_provider.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  final int userId;
  const ChangePasswordScreen({super.key, required this.userId});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final result =
        await ref.read(usersMutationProvider.notifier).changePassword(
              widget.userId,
              currentPassword: _currentController.text,
              newPassword: _newController.text,
            );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.when(
      success: (_) {
        AppSnackbar.success(context, 'تم تغيير كلمة المرور بنجاح');
        context.pop();
      },
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'تغيير كلمة المرور',
      showBottomNav: false,
      bottomBar: AppBottomActionBar(
        children: [
          AppButton(
            label: 'تحديث كلمة المرور',
            icon: Icons.check,
            isLoading: _isSubmitting,
            onPressed: _submit,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.screenWithActionBar,
          children: [
            AppTextField(
              controller: _currentController,
              label: 'كلمة المرور الحالية',
              prefixIcon: const Icon(Icons.lock_outline),
              obscureText: _obscureCurrent,
              suffixIcon: IconButton(
                icon: Icon(_obscureCurrent
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined),
                tooltip: _obscureCurrent
                    ? 'إظهار كلمة المرور'
                    : 'إخفاء كلمة المرور',
                onPressed: () =>
                    setState(() => _obscureCurrent = !_obscureCurrent),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _newController,
              label: 'كلمة المرور الجديدة',
              prefixIcon: const Icon(Icons.lock_reset),
              obscureText: _obscureNew,
              suffixIcon: IconButton(
                icon: Icon(_obscureNew
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined),
                tooltip:
                    _obscureNew ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
              validator: (v) =>
                  Validators.minLength(v, 4, field: 'كلمة المرور الجديدة'),
            ),
          ],
        ),
      ),
    );
  }
}
