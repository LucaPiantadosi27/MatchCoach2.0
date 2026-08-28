import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'design_system/theme/app_theme.dart';
import 'router/app_router.dart';

class MatchCoachApp extends StatelessWidget {
  final bool showOnboarding;
  final bool isAuthenticated;

  const MatchCoachApp({
    super.key,
    this.showOnboarding = true,
    this.isAuthenticated = false,
  });

  @override
  Widget build(BuildContext context) {
    final router = AppRouter.create(
      showOnboarding: showOnboarding,
      isAuthenticated: isAuthenticated,
    );

    return MaterialApp.router(
      title: 'MatchCoach-AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}
