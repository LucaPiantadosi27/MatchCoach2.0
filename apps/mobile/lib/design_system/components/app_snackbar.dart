import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

enum AppSnackbarVariant { info, success, warning, error }

class AppSnackbar {
  static void show(
    BuildContext context,
    String message, {
    AppSnackbarVariant variant = AppSnackbarVariant.info,
  }) {
    final color = switch (variant) {
      AppSnackbarVariant.info => AppColors.brandSecondary,
      AppSnackbarVariant.success => AppColors.stateSuccess,
      AppSnackbarVariant.warning => AppColors.stateWarning,
      AppSnackbarVariant.error => AppColors.stateError,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.backgroundSurfaceElevated,
        elevation: 0,
        margin: const EdgeInsets.all(AppSpacing.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: color),
        ),
        content: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(message, style: AppTypography.body)),
          ],
        ),
      ));
  }
}
