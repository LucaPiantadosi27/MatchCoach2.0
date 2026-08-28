import 'package:flutter/material.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../design_system/components/empty_state.dart';
import '../../design_system/components/app_button.dart';

class VideoScreen extends StatelessWidget {
  final VoidCallback? onUpload;

  const VideoScreen({super.key, this.onUpload});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundBase,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text('ANALISI VIDEO', style: AppTypography.headline),
      ),
      body: Center(
        child: EmptyState(
          title: 'Nessun video',
          description: 'Carica una partita per l\'analisi AI.',
          icon: Icons.movie_filter,
          action: onUpload != null
              ? AppButton(label: 'Carica video', onPressed: onUpload)
              : null,
        ),
      ),
    );
  }
}
