import 'package:flutter/material.dart';
import '../../design_system/components/app_button.dart';
import '../../design_system/components/app_card.dart';
import '../../design_system/components/ai_badge.dart';
import '../../design_system/components/status_chip.dart';
import '../../design_system/components/empty_state.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_typography.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onBoard;
  final VoidCallback? onSchemes;
  final VoidCallback? onVideo;
  final VoidCallback? onAssistant;

  const HomeScreen({
    super.key,
    this.onBoard,
    this.onSchemes,
    this.onVideo,
    this.onAssistant,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MATCHCOACH', style: AppTypography.headline),
              Text('Dashboard tattica', style: AppTypography.label),
              const SizedBox(height: AppSpacing.xl),
              _buildUserCard(),
              const SizedBox(height: AppSpacing.xl),
              Text('ACCESSO RAPIDO', style: AppTypography.label),
              const SizedBox(height: AppSpacing.md),
              _buildQuickAccessGrid(),
              const SizedBox(height: AppSpacing.xl),
              Text('SNAPSHOT RECENTI', style: AppTypography.label),
              const SizedBox(height: AppSpacing.md),
              _buildRecentSnapshots(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'home-assistant-fab',
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: AppColors.textOnBrand,
        onPressed: onAssistant,
        icon: const Icon(Icons.auto_awesome),
        label: Text('Assistente AI', style: AppTypography.bodyStrong),
      ),
    );
  }

  Widget _buildUserCard() {
    return AppCard(
      shape: AppCardShape.cut,
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.brandPrimary,
            child: Icon(Icons.person, color: AppColors.textOnBrand, size: 28),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('coach@matchcoach.test', style: AppTypography.bodyStrong),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    StatusChip(status: Status.done, label: 'Free'),
                    const SizedBox(width: AppSpacing.sm),
                    Text('12/20 schemi', style: AppTypography.caption),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.4,
      children: [
        _quickAccessCard(Icons.sports, 'Lavagna', 'Disegna schemi', onBoard),
        _quickAccessCard(Icons.folder, 'Schemi', 'Libreria', onSchemes),
        _quickAccessCard(Icons.movie, 'Video AI', 'Analisi partite', onVideo),
        _quickAccessCard(Icons.auto_awesome, 'Assistente', 'Chiedi all\'AI', onAssistant),
      ],
    );
  }

  Widget _quickAccessCard(IconData icon, String title, String subtitle, VoidCallback? onTap) {
    return AppCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.brandPrimary, size: 32),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: AppTypography.bodyStrong),
          Text(subtitle, style: AppTypography.caption),
        ],
      ),
    );
  }

  Widget _buildRecentSnapshots() {
    final snapshots = [
      ('4-2-3-1 base', '2h fa'),
      ('Calcio d\'angolo', 'ieri'),
      ('Transizione difesa', '3 gni fa'),
    ];

    if (snapshots.isEmpty) {
      return EmptyState(
        title: 'Nessuno snapshot',
        description: 'Crea il tuo primo schema dalla lavagna.',
        icon: Icons.image_not_supported,
        action: onBoard != null
            ? AppButton(label: 'Vai alla lavagna', onPressed: onBoard)
            : null,
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: snapshots.length,
      itemBuilder: (context, i) {
        final (name, timeAgo) = snapshots[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: AppCard(
            onTap: onSchemes,
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  color: AppColors.brandTint,
                  child: Icon(Icons.image, color: AppColors.brandPrimary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppTypography.bodyStrong),
                      Text(timeAgo, style: AppTypography.caption),
                    ],
                  ),
                ),
                if (i == 0) const AiBadge(label: 'Suggerito'),
              ],
            ),
          ),
        );
      },
    );
  }
}
