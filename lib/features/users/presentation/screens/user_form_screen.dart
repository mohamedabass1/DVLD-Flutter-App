import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../people/application/providers/people_provider.dart';
import '../../application/providers/users_provider.dart';

/// Create (personId == null path picks a Person) or Edit (username only,
/// per UsersRepository.update — password changes go through the dedicated
/// change-password screen).
class UserFormScreen extends ConsumerStatefulWidget {
  final int? userId;
  const UserFormScreen({super.key, this.userId});

  bool get isEdit => userId != null;

  @override
  ConsumerState<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends ConsumerState<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  int? _personId;
  bool _isSubmitting = false;
  bool _prefilled = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!widget.isEdit && _personId == null) {
      AppSnackbar.error(context, 'الرجاء اختيار الشخص المرتبط بالحساب');
      return;
    }

    setState(() => _isSubmitting = true);
    final notifier = ref.read(usersMutationProvider.notifier);
    final result = widget.isEdit
        ? await notifier.update(widget.userId!,
            username: _usernameController.text.trim())
        : await notifier.create(
            personId: _personId!,
            username: _usernameController.text.trim(),
            password: _passwordController.text,
          );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.when(
      success: (_) {
        AppSnackbar.success(context,
            widget.isEdit ? 'تم تحديث المستخدم' : 'تم إنشاء المستخدم بنجاح');
        context.pop();
      },
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync =
        widget.isEdit ? ref.watch(userByIdProvider(widget.userId!)) : null;
    final peopleAsync = widget.isEdit ? null : ref.watch(peopleListProvider);

    final ready = widget.isEdit
        ? (userAsync?.hasValue ?? false)
        : (peopleAsync?.hasValue ?? false);

    return AppScaffold(
      title: widget.isEdit ? 'تعديل مستخدم' : 'مستخدم جديد',
      showBottomNav: false,
      bottomBar: ready
          ? AppBottomActionBar(
              children: [
                AppButton(
                  label: widget.isEdit ? 'حفظ التعديلات' : 'إنشاء المستخدم',
                  icon: widget.isEdit ? Icons.save_outlined : Icons.check,
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            )
          : null,
      body: widget.isEdit
          ? userAsync!.when(
              loading: () => const LoadingView(),
              error: (err, __) => ErrorView(
                  message: err.toString(),
                  onRetry: () =>
                      ref.invalidate(userByIdProvider(widget.userId!))),
              data: (user) {
                if (!_prefilled) {
                  _usernameController.text = user.username;
                  _prefilled = true;
                }
                return _buildForm(null);
              },
            )
          : peopleAsync!.when(
              loading: () => const LoadingView(),
              error: (err, __) => ErrorView(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(peopleListProvider)),
              data: (people) => _buildForm(people),
            ),
    );
  }

  Widget _buildForm(List<dynamic>? people) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: AppSpacing.screenWithActionBar,
        children: [
          if (!widget.isEdit && people != null) ...[
            DropdownButtonFormField<int>(
              initialValue: _personId,
              isExpanded: true,
              decoration: const InputDecoration(
                  labelText: 'الشخص المرتبط بالحساب',
                  prefixIcon: Icon(Icons.person_outline)),
              items: people
                  .map<DropdownMenuItem<int>>((p) => DropdownMenuItem(
                      value: p.personId as int,
                      child: Text(p.fullName as String)))
                  .toList(),
              onChanged: (v) => setState(() => _personId = v),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppTextField(
            controller: _usernameController,
            label: 'اسم المستخدم',
            prefixIcon: const Icon(Icons.alternate_email),
            validator: (v) => Validators.required(v, field: 'اسم المستخدم'),
          ),
          if (!widget.isEdit) ...[
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _passwordController,
              label: 'كلمة المرور',
              prefixIcon: const Icon(Icons.lock_outline),
              obscureText: true,
              validator: Validators.password,
            ),
          ],
        ],
      ),
    );
  }
}
