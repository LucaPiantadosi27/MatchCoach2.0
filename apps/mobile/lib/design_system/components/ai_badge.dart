import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import '../tokens/app_shadows.dart';

class AiBadge extends StatelessWidget {
  final String label;

  const AiBadge({super.key, this.label = 'AI'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        boxShadow: AppShadows.glowList,
      ),
      child: Text(
        label,
        style: AppTypography.label.copyWith(color: AppColors.textOnBrand),
      ),
    );
  }
}
