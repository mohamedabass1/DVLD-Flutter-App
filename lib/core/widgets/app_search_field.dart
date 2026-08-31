import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A rounded "pill" search field with a search icon and a reactive clear
/// button. Used by every list screen for consistent filtering.
class AppSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  const AppSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppColors.surface,
            prefixIcon: const Icon(Icons.search, color: AppColors.textTertiary),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'مسح',
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
            border: const OutlineInputBorder(
              borderRadius: AppRadius.rPill,
              borderSide: BorderSide(color: AppColors.hairline),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppRadius.rPill,
              borderSide: BorderSide(color: AppColors.hairline),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: AppRadius.rPill,
              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        );
      },
    );
  }
}
