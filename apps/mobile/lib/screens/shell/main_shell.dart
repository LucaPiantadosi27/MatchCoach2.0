import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_typography.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const MainShell({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  static const _items = [
    (Icons.home, 'Home'),
    (Icons.sports, 'Lavagna'),
    (Icons.folder, 'Schemi'),
    (Icons.movie, 'Video'),
    (Icons.sports_soccer, 'Partite'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (i) => _onTap(context, i),
        backgroundColor: AppColors.backgroundSurface,
        selectedItemColor: AppColors.brandPrimary,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: AppTypography.caption,
        unselectedLabelStyle: AppTypography.caption,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        items: _items.map((e) => BottomNavigationBarItem(
          icon: Icon(e.$1),
          label: e.$2,
        )).toList(),
      ),
      floatingActionButton: currentIndex == 0
          ? FloatingActionButton(
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: AppColors.textOnBrand,
              onPressed: () => context.push('/assistant'),
              child: const Icon(Icons.auto_awesome),
            )
          : null,
    );
  }

  void _onTap(BuildContext context, int index) {
    final routes = ['/home', '/board', '/schemes', '/video', '/matches'];
    context.go(routes[index]);
  }
}
