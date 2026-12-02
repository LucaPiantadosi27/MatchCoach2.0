import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/onboarding_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/tactical_board_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/schemes/schemes_screen.dart';
import '../screens/video/video_screen.dart';
import '../screens/matches/matches_screen.dart';
import '../screens/matches/calendar_screen.dart';
import '../screens/matches/dashboard_screen.dart';
import '../screens/shell/main_shell.dart';
import '../screens/tactical_chat_screen.dart';
import '../screens/recordings/recording_viewer_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String board = '/board';
  static const String schemes = '/schemes';
  static const String video = '/video';
  static const String matches = '/matches';
  static const String calendar = '/calendar';
  static const String dashboard = '/dashboard';
  static const String assistant = '/assistant';

  static GoRouter create({
    bool showOnboarding = true,
    bool isAuthenticated = false,
  }) {
    final rootNavigatorKey = GlobalKey<NavigatorState>();

    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: splash,
      routes: [
        GoRoute(
          path: splash,
          builder: (context, state) => SplashScreen(
            onComplete: () {
              if (showOnboarding) {
                context.go(onboarding);
              } else if (isAuthenticated) {
                context.go(home);
              } else {
                context.go(login);
              }
            },
          ),
        ),
        GoRoute(
          path: onboarding,
          builder: (context, state) => OnboardingScreen(
            onComplete: () => context.go(login),
          ),
        ),
        GoRoute(
          path: login,
          builder: (context, state) => LoginScreen(
            onLogin: () => context.go(home),
            onRegister: () => context.go(register),
          ),
        ),
        GoRoute(
          path: register,
          builder: (context, state) => RegisterScreen(
            onRegister: () => context.go(home),
            onLogin: () => context.go(login),
          ),
        ),
        GoRoute(
          path: home,
          builder: (context, state) => MainShell(
            currentIndex: 0,
            child: HomeScreen(
              onBoard: () => context.go(board),
              onSchemes: () => context.go(schemes),
              onVideo: () => context.go(video),
              onAssistant: () => context.push(assistant),
            ),
          ),
        ),
        GoRoute(
          path: board,
          builder: (context, state) => MainShell(
            currentIndex: 1,
            child: const TacticalBoardScreen(),
          ),
        ),
        GoRoute(
          path: schemes,
          builder: (context, state) => MainShell(
            currentIndex: 2,
            child: SchemesScreen(onOpen: () => context.go(board)),
          ),
        ),
        GoRoute(
          path: video,
          builder: (context, state) => MainShell(
            currentIndex: 3,
            child: const VideoScreen(),
          ),
        ),
        GoRoute(
          path: matches,
          builder: (context, state) => MainShell(
            currentIndex: 4,
            child: const MatchesScreen(),
          ),
        ),
        GoRoute(
          path: assistant,
          builder: (context, state) => const TacticalChatScreen(),
        ),
        GoRoute(
          path: '/recording/:id',
          builder: (context, state) => RecordingViewerScreen(recordingId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: calendar,
          builder: (context, state) => const CalendarScreen(),
        ),
        GoRoute(
          path: dashboard,
          builder: (context, state) => const DashboardScreen(),
        ),
      ],
    );
  }
}
