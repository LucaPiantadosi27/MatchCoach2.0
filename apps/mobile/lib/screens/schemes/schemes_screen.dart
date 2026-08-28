import 'package:flutter/material.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../design_system/components/app_card.dart';
import '../../design_system/components/ai_badge.dart';
import '../../design_system/components/empty_state.dart';
import '../../design_system/components/app_button.dart';

class SchemesScreen extends StatelessWidget {
  final VoidCallback? onOpen;

  const SchemesScreen({super.key, this.onOpen});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.backgroundBase,
        appBar: AppBar(
          backgroundColor: AppColors.backgroundBase,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          title: Text('SCHEMI', style: AppTypography.headline),
          bottom: const TabBar(
            labelColor: AppColors.brandPrimary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.brandPrimary,
            tabs: [
              Tab(text: 'Snapshot'),
              Tab(text: 'Registrazioni'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildSnapshotList(),
            _buildRecordingList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSnapshotList() {
    final items = [
      ('Schema A', '01/09/2026'),
      ('Calcio d\'angolo', '28/08/2026'),
    ];

    if (items.isEmpty) {
      return EmptyState(
        title: 'Nessuno schema',
        description: 'Crea il tuo primo schema tattico.',
        action: onOpen != null ? AppButton(label: 'Nuovo schema', onPressed: onOpen) : null,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final (name, date) = items[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: AppCard(
            onTap: onOpen,
            child: Row(
              children: [
                Container(
                  width: 72,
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
                      Text(date, style: AppTypography.caption),
                    ],
                  ),
                ),
                if (i == 0) const AiBadge(label: 'AI'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecordingList() {
    return EmptyState(
      title: 'Nessuna registrazione',
      description: 'Registra i movimenti sulla lavagna per ritrovarli qui.',
      icon: Icons.videocam_off,
    );
  }
}
