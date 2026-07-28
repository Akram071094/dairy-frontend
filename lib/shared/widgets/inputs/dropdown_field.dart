import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_typography.dart';
import 'input_decoration.dart';

class DropdownField<T> extends StatelessWidget {
  final String label;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final String? hint;

  const DropdownField({
    super.key,
    required this.label,
    required this.items,
    this.value,
    this.onChanged,
    this.validator,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: AppTypography.bodySmall.copyWith(
          color: AppColors.textSecondary,
        ),
        hintStyle: AppTypography.bodySmall.copyWith(
          color: AppColors.textSecondary.withValues(alpha: 0.7),
        ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: AppDimensions.fieldPadding,
        border: inputBorder(AppColors.border),
        enabledBorder: inputBorder(AppColors.border),
        focusedBorder: inputBorder(AppColors.borderFocus).copyWith(
          borderSide: const BorderSide(color: AppColors.borderFocus, width: 2),
        ),
        errorBorder: inputBorder(AppColors.borderError),
        focusedErrorBorder: inputBorder(AppColors.borderError).copyWith(
          borderSide: const BorderSide(color: AppColors.borderError, width: 2),
        ),
        errorStyle: AppTypography.caption.copyWith(color: AppColors.error),
      ),
      style: AppTypography.body.copyWith(color: AppColors.text),
      dropdownColor: AppColors.surface,
      icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
      borderRadius: AppDimensions.radiusMd,
    );
  }
}
