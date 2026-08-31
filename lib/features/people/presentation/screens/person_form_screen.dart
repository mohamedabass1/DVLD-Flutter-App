import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../../../shared/enums/gender.dart';
import '../../../countries/application/providers/countries_provider.dart';
import '../../../countries/data/models/country_dto.dart';
import '../../application/providers/people_provider.dart';
import '../../data/models/person_dto.dart';
import '../../data/models/person_form_data.dart';

/// Handles BOTH create (personId == null) and edit (personId != null),
/// matching the SOP's guidance to avoid duplicate Create/Update models
/// when the payload shape is the same (section 5).
class PersonFormScreen extends ConsumerStatefulWidget {
  final int? personId;
  const PersonFormScreen({super.key, this.personId});

  bool get isEdit => personId != null;

  @override
  ConsumerState<PersonFormScreen> createState() => _PersonFormScreenState();
}

class _PersonFormScreenState extends ConsumerState<PersonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nationalNoController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  int? _countryId;
  Gender _gender = Gender.male;
  DateTime? _dateOfBirth;
  XFile? _pickedImageFile;
  Uint8List? _pickedImageBytes;
  String? _existingImagePath;
  bool _isSubmitting = false;
  bool _prefilled = false;

  @override
  void dispose() {
    _nationalNoController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _prefill(PersonDto person, List<CountryDto> countries) {
    if (_prefilled) return;
    _nationalNoController.text = person.nationalNo;
    _firstNameController.text = person.firstName;
    _lastNameController.text = person.lastName;
    _phoneController.text = person.phone ?? '';
    _emailController.text = person.email;
    _addressController.text = person.address;
    _gender = person.gender;
    _dateOfBirth = person.dateOfBirth;
    _existingImagePath = person.imagePath;
    final match = countries.where((c) => c.countryName == person.countryName);
    if (match.isNotEmpty) _countryId = match.first.countryId;
    _prefilled = true;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _pickedImageFile = file;
      _pickedImageBytes = bytes;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_countryId == null) {
      AppSnackbar.error(context, 'الرجاء اختيار الدولة');
      return;
    }
    if (_dateOfBirth == null) {
      AppSnackbar.error(context, 'الرجاء اختيار تاريخ الميلاد');
      return;
    }

    setState(() => _isSubmitting = true);

    final formData = PersonFormData(
      nationalNo: _nationalNoController.text.trim(),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      countryId: _countryId!,
      dateOfBirth: _dateOfBirth!,
      gender: _gender.value,
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
      image: _pickedImageFile,
    );

    final mutation = ref.read(peopleMutationProvider.notifier);
    final result = widget.isEdit
        ? await mutation.update(widget.personId!, formData)
        : await mutation.create(formData);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.when(
      success: (_) {
        AppSnackbar.success(context,
            widget.isEdit ? 'تم تحديث بيانات الشخص' : 'تم إنشاء الشخص بنجاح');
        context.pop();
      },
      failure: (message) => AppSnackbar.error(context, message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final countriesAsync = ref.watch(countriesListProvider);
    final personAsync =
        widget.isEdit ? ref.watch(personByIdProvider(widget.personId!)) : null;

    final ready = countriesAsync.hasValue &&
        (!widget.isEdit || (personAsync?.hasValue ?? false));

    return AppScaffold(
      title: widget.isEdit ? 'تعديل بيانات شخص' : 'إضافة شخص جديد',
      showBottomNav: false,
      bottomBar: ready
          ? AppBottomActionBar(
              children: [
                AppButton(
                  label: widget.isEdit ? 'حفظ التعديلات' : 'إنشاء',
                  icon: widget.isEdit ? Icons.save_outlined : Icons.check,
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            )
          : null,
      body: countriesAsync.when(
        loading: () => const SkeletonForm(),
        error: (err, __) => ErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(countriesListProvider)),
        data: (countries) {
          if (widget.isEdit) {
            return personAsync!.when(
              loading: () => const SkeletonForm(),
              error: (err, __) => ErrorView(
                message: err.toString(),
                onRetry: () =>
                    ref.invalidate(personByIdProvider(widget.personId!)),
              ),
              data: (person) {
                _prefill(person, countries);
                return _buildForm(countries);
              },
            );
          }
          return _buildForm(countries);
        },
      ),
    );
  }

  Widget _buildForm(List<CountryDto> countries) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: AppSpacing.screenWithActionBar,
        children: [
          Center(child: _buildAvatarPicker()),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: Text('اضغط لإضافة صورة',
                style: Theme.of(context).textTheme.labelSmall),
          ),
          const SizedBox(height: AppSpacing.lg),
          _sectionLabel('المعلومات الأساسية'),
          AppTextField(
            controller: _nationalNoController,
            label: 'الرقم الوطني',
            prefixIcon: const Icon(Icons.badge_outlined),
            keyboardType: TextInputType.number,
            validator: Validators.nationalNo,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _firstNameController,
                  label: 'الاسم الأول',
                  validator: (v) =>
                      Validators.required(v, field: 'الاسم الأول'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppTextField(
                  controller: _lastNameController,
                  label: 'الاسم الأخير',
                  validator: (v) =>
                      Validators.required(v, field: 'الاسم الأخير'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: _pickDate,
            borderRadius: AppRadius.rMd,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'تاريخ الميلاد',
                prefixIcon: Icon(Icons.calendar_today_outlined),
              ),
              child: Text(
                _dateOfBirth == null
                    ? 'اختر التاريخ'
                    : DateFormatter.display(_dateOfBirth),
                style: TextStyle(
                    color: _dateOfBirth == null
                        ? AppColors.textTertiary
                        : AppColors.textPrimary),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<Gender>(
            initialValue: _gender,
            decoration: const InputDecoration(
                labelText: 'الجنس', prefixIcon: Icon(Icons.wc)),
            items: Gender.values
                .map((g) =>
                    DropdownMenuItem(value: g, child: Text(g.labelAr)))
                .toList(),
            onChanged: (v) => setState(() => _gender = v ?? Gender.male),
          ),
          const SizedBox(height: AppSpacing.xl),
          _sectionLabel('معلومات الاتصال'),
          DropdownButtonFormField<int>(
            initialValue: _countryId,
            isExpanded: true,
            decoration: const InputDecoration(
                labelText: 'الدولة', prefixIcon: Icon(Icons.public)),
            items: countries
                .map((c) => DropdownMenuItem(
                    value: c.countryId, child: Text(c.countryName)))
                .toList(),
            onChanged: (v) => setState(() => _countryId = v),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _phoneController,
            label: 'الهاتف (اختياري)',
            prefixIcon: const Icon(Icons.phone_outlined),
            keyboardType: TextInputType.phone,
            validator: Validators.phone,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _emailController,
            label: 'البريد الإلكتروني',
            prefixIcon: const Icon(Icons.email_outlined),
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _addressController,
            label: 'العنوان',
            prefixIcon: const Icon(Icons.home_outlined),
            maxLines: 2,
            validator: (v) => Validators.required(v, field: 'العنوان'),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarPicker() {
    return Semantics(
      button: true,
      label: 'إضافة صورة',
      child: GestureDetector(
        onTap: _pickImage,
        child: Stack(
          children: [
            _pickedImageBytes != null
                ? ClipOval(
                    child: Image.memory(_pickedImageBytes!,
                        width: 96, height: 96, fit: BoxFit.cover),
                  )
                : NetworkImageWidget(
                    imagePath: _existingImagePath,
                    name:
                        '${_firstNameController.text} ${_lastNameController.text}'
                            .trim(),
                    size: 96,
                  ),
            PositionedDirectional(
              bottom: 0,
              start: 0,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2.5),
                ),
                child: const Icon(Icons.photo_camera,
                    size: 16, color: AppColors.onSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md, right: 2),
      child: Text(text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall),
    );
  }
}
