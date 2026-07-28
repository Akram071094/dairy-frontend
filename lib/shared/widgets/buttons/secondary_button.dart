import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/constants/ui_constants.dart';
import '../../widgets/display/pulsing_loader.dart';

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final Widget? icon;

  const SecondaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: UiConstants.buttonHeight,
      child: OutlinedButton(
        onPressed: isLoading ? null : onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          disabledForegroundColor: AppColors.textSecondary.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.radiusMd,
            side: BorderSide(color: AppColors.border, width: 1.5),
          ),
          padding: AppDimensions.buttonPadding,
        ),
        child: isLoading
            ? const PulsingLoader(color: AppColors.primary)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) icon!,
                  if (icon != null) const SizedBox(width: 8),
                  Text(label, style: AppTypography.button),
                ],
              ),
      ),
    );
  }
}
