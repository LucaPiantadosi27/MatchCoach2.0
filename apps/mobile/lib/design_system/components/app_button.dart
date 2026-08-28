import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_typography.dart';

enum AppButtonVariant { primary, secondary, ghost, destructive }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final Widget? icon;
  final bool expanded;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool disabled = onPressed == null || isLoading;

    final (background, foreground, border) = switch (variant) {
      AppButtonVariant.primary => (AppColors.brandPrimary, AppColors.textOnBrand, null),
      AppButtonVariant.secondary => (AppColors.brandSecondary, AppColors.textPrimary, null),
      AppButtonVariant.ghost => (Colors.transparent, AppColors.brandPrimary, AppColors.brandPrimary),
      AppButtonVariant.destructive => (AppColors.stateError, AppColors.textPrimary, null),
    };

    final child = isLoading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(AppColors.textPrimary),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: AppSpacing.sm)],
              Text(label, style: AppTypography.bodyStrong),
            ],
          );

    final button = MaterialButton(
      onPressed: disabled ? null : onPressed,
      color: background,
      disabledColor: background.withValues(alpha: 0.4),
      textColor: foreground,
      disabledTextColor: AppColors.textDisabled,
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: border != null && !disabled
            ? BorderSide(color: border)
            : BorderSide.none,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: child,
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
