import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matchcoach_mobile/design_system/theme/app_theme.dart';
import 'package:matchcoach_mobile/screens/tactical_board_screen.dart';

void main() {
  testWidgets('Tactical board renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const TacticalBoardScreen(),
        ),
      ),
    );
    expect(find.text('MatchCoach — Lavagna tattica'), findsOneWidget);
  });
}
