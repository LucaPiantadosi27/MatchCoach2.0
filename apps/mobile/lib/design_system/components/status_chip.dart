import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

enum Status { pending, processing, done, error, cancelled }

class StatusChip extends StatelessWidget {
  final Status status;
  final String? label;

  const StatusChip({super.key, required this.status, this.label});

  @override
  Widget build(BuildContext context) {
    final (color, text) = switch (status) {
      Status.pending => (AppColors.textSecondary, 'In attesa'),
      Status.processing => (AppColors.stateWarning, 'In elaborazione'),
      Status.done => (AppColors.stateSuccess, 'Completato'),
      Status.error => (AppColors.stateError, 'Errore'),
      Status.cancelled => (AppColors.textDisabled, 'Annullato'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label ?? text,
        style: AppTypography.label.copyWith(color: color),
      ),
    );
  }
}
