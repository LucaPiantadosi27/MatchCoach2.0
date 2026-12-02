import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'design_system/theme/app_theme.dart';
import 'router/app_router.dart';

class MatchCoachApp extends StatefulWidget {
  final bool showOnboarding;
  final bool isAuthenticated;

  const MatchCoachApp({
    super.key,
    this.showOnboarding = true,
    this.isAuthenticated = false,
  });

  @override
  State<MatchCoachApp> createState() => _MatchCoachAppState();
}

class _MatchCoachAppState extends State<MatchCoachApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.create(
      showOnboarding: widget.showOnboarding,
      isAuthenticated: widget.isAuthenticated,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MatchCoach-AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      routerConfig: _router,
    );
  }
}
