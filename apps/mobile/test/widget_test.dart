import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matchcoach_mobile/app.dart';

Future<void> pumpPastSplash(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2, milliseconds: 100));
  await tester.pumpAndSettle();
}

Future<void> pumpMatchCoachApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: MatchCoachApp()));
}

void main() {
  testWidgets('splash advances to onboarding', (tester) async {
    await pumpMatchCoachApp(tester);
    expect(find.text('MatchCoach-AI'), findsOneWidget);

    await pumpPastSplash(tester);

    expect(find.text('Disegna schemi e muovi le pedine'), findsOneWidget);
    expect(find.text('Salta'), findsOneWidget);
  });

  testWidgets('onboarding and login tap through to home', (tester) async {
    await pumpMatchCoachApp(tester);
    await pumpPastSplash(tester);

    await tester.tap(find.text('Salta'));
    await tester.pumpAndSettle();
    expect(find.text('Bentornato'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).at(0),
      'coach@matchcoach.test',
    );
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Accedi'));
    await tester.pumpAndSettle();

    expect(find.text('MATCHCOACH'), findsOneWidget);
    expect(find.text('Dashboard tattica'), findsOneWidget);
    expect(find.text('Lavagna'), findsWidgets);
  });

  testWidgets('bottom navigation tabs render', (tester) async {
    await pumpMatchCoachApp(tester);
    await pumpPastSplash(tester);
    await tester.tap(find.text('Salta'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).at(0),
      'coach@matchcoach.test',
    );
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Accedi'));
    await tester.pumpAndSettle();

    Future<void> tapTab(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
    }

    await tapTab('Lavagna');
    expect(find.text('Nuovo Schema'), findsOneWidget);

    await tapTab('Schemi');
    expect(find.text('SCHEMI'), findsOneWidget);

    await tapTab('Video');
    expect(find.text('ANALISI VIDEO'), findsOneWidget);

    await tapTab('Partite');
    expect(find.text('Partite'), findsWidgets);
  });
}
