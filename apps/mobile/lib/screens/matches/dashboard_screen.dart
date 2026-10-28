import 'package:flutter/material.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_typography.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundBase,
        surfaceTintColor: Colors.transparent,
        title: Text('Dashboard', style: AppTypography.title),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                _KpiCard(label: 'Partite', value: '12'),
                SizedBox(width: 12),
                _KpiCard(label: 'Schemi', value: '48'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: const [
                _KpiCard(label: 'Vittorie', value: '8'),
                SizedBox(width: 12),
                _KpiCard(label: 'Goal fatti', value: '34'),
              ],
            ),
            const SizedBox(height: 24),
            Text('Goal per partita', style: AppTypography.bodyStrong),
            const SizedBox(height: 12),
            Container(
              height: 180,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.backgroundSurface.withValues(alpha: AppOpacity.surface),
                border: Border.all(color: AppColors.borderSubtle),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  _Bar(value: 1.2, label: '1'),
                  _Bar(value: 2.4, label: '2'),
                  _Bar(value: 1.8, label: '3'),
                  _Bar(value: 3.2, label: '4'),
                  _Bar(value: 2.6, label: '5'),
                  _Bar(value: 3.0, label: '6'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  const _KpiCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.backgroundSurface.withValues(alpha: AppOpacity.surface),
          border: Border.all(color: AppColors.borderSubtle),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: AppTypography.display.copyWith(fontSize: 28)),
            const SizedBox(height: 4),
            Text(label, style: AppTypography.caption),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double value;
  final String label;
  const _Bar({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final max = 4.0;
    final heightFactor = (value / max).clamp(0.0, 1.0);
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: 120 * heightFactor,
            decoration: BoxDecoration(
              color: AppColors.brandPrimary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}
