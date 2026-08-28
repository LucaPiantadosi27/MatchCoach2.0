import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

class CoordinateReadout extends StatelessWidget {
  final double x;
  final double y;

  const CoordinateReadout({super.key, required this.x, required this.y});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.borderBrand),
      ),
      child: Text(
        'X ${x.toStringAsFixed(2)} / Y ${y.toStringAsFixed(2)}',
        style: AppTypography.readout.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}
