import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_motion.dart';
import '../../design_system/tokens/app_spacing.dart';
import '../../design_system/tokens/app_typography.dart';
import '../../router/app_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const MainShell({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  static const _items = [
    (PhosphorIconsRegular.house, PhosphorIconsFill.house, 'Home', AppRouter.home),
    (PhosphorIconsRegular.target, PhosphorIconsFill.target, 'Lavagna', AppRouter.board),
    (PhosphorIconsRegular.folder, PhosphorIconsFill.folder, 'Schemi', AppRouter.schemes),
    (PhosphorIconsRegular.videoCamera, PhosphorIconsFill.videoCamera, 'Video AI', AppRouter.video),
    (PhosphorIconsRegular.soccerBall, PhosphorIconsFill.soccerBall, 'Partite', AppRouter.matches),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: child,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Assistente AI',
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: AppColors.textOnBrand,
        elevation: 0,
        onPressed: () => context.push(AppRouter.assistant),
        child: const Icon(PhosphorIconsFill.sparkle),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: AppColors.backgroundSurface,
        shape: const CircularNotchedRectangle(),
        notchMargin: AppSpacing.sm,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++) ...[
              if (i == 2) const SizedBox(width: 64),
              Expanded(child: _NavItem(
                regular: _items[i].$1,
                fill: _items[i].$2,
                label: _items[i].$3,
                selected: i == currentIndex,
                onTap: () => context.go(_items[i].$4),
              )),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData regular;
  final IconData fill;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.regular,
    required this.fill,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.brandPrimary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: AppMotion.fast,
              child: Icon(selected ? fill : regular, key: ValueKey(selected), color: color, size: 24),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.caption.copyWith(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
