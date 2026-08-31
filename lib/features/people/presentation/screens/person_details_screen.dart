import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/detail_hero.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/info_section.dart';
import '../../application/providers/people_provider.dart';

class PersonDetailsScreen extends ConsumerWidget {
  final int personId;
  const PersonDetailsScreen({super.key, required this.personId});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'حذف الشخص',
      message: 'هل أنت متأكد من حذف هذا الشخص؟ لا يمكن التراجع عن هذا الإجراء.',
      confirmLabel: 'حذف',
      confirmColor: AppColors.error,
      icon: Icons.delete_outline,
    );
    if (!confirmed) return;

    final result =
        await ref.read(peopleMutationProvider.notifier).delete(personId);
    if (!context.mounted) return;

    result.when(
      success: (_) {
        AppSnackbar.success(context, 'تم حذف الشخص بنجاح');
        context.pop();
      },
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personAsync = ref.watch(personByIdProvider(personId));

    return AppScaffold(
      title: 'تفاصيل الشخص',
      showBottomNav: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          tooltip: 'تعديل',
          onPressed: () => context.push('/people/$personId/edit'),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'حذف',
          onPressed: () => _delete(context, ref),
        ),
      ],
      body: personAsync.when(
        loading: () => const SkeletonDetail(),
        error: (err, __) => ErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(personByIdProvider(personId)),
        ),
        data: (person) {
          return ListView(
            padding: AppSpacing.screen,
            children: [
              DetailHero(
                imagePath: person.imagePath,
                name: person.fullName,
                subtitle: 'الرقم الوطني: ${person.nationalNo}',
                heroTag: 'person-$personId',
              ),
              const SizedBox(height: AppSpacing.lg),
              InfoSection(
                rows: [
                  InfoRow(
                      icon: Icons.public,
                      label: 'الدولة',
                      value: person.countryName),
                  InfoRow(
                      icon: Icons.cake_outlined,
                      label: 'تاريخ الميلاد',
                      value: DateFormatter.display(person.dateOfBirth)),
                  InfoRow(
                      icon: Icons.wc,
                      label: 'الجنس',
                      value: person.gender.labelAr),
                  InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'الهاتف',
                      value: person.phone ?? '—'),
                  InfoRow(
                      icon: Icons.email_outlined,
                      label: 'البريد الإلكتروني',
                      value: person.email),
                  InfoRow(
                      icon: Icons.home_outlined,
                      label: 'العنوان',
                      value: person.address),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
