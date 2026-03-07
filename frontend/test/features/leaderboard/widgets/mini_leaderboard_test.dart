import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';
import 'package:overcast/features/leaderboard/providers/leaderboard_provider.dart';
import 'package:overcast/features/leaderboard/widgets/mini_leaderboard.dart';

void main() {
  const testGroupId = 'g1';

  List<LeaderboardEntryModel> generateEntries(int count) {
    return List.generate(
      count,
      (i) => LeaderboardEntryModel(
        rank: i + 1,
        userId: 'u${i + 1}',
        displayName: 'Player ${i + 1}',
        totalPoints: (100 - i * 10).toDouble(),
      ),
    );
  }

  Widget buildWidget(List<LeaderboardEntryModel> entries) {
    return ProviderScope(
      overrides: [
        leaderboardProvider(testGroupId)
            .overrideWith((ref) => Future.value(entries)),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: MiniLeaderboard(groupId: testGroupId),
        ),
      ),
    );
  }

  group('MiniLeaderboard', () {
    testWidgets('shows up to 5 entries', (tester) async {
      final entries = generateEntries(5);
      await tester.pumpWidget(buildWidget(entries));
      await tester.pumpAndSettle();

      for (int i = 0; i < 5; i++) {
        expect(find.text('Player ${i + 1}'), findsOneWidget);
      }
    });

    testWidgets('shows only 5 entries when more than 5 exist',
        (tester) async {
      final entries = generateEntries(8);
      await tester.pumpWidget(buildWidget(entries));
      await tester.pumpAndSettle();

      // First 5 should appear
      for (int i = 0; i < 5; i++) {
        expect(find.text('Player ${i + 1}'), findsOneWidget);
      }
      // 6th and beyond should not appear in the list
      expect(find.text('Player 6'), findsNothing);
    });

    testWidgets('shows View all when more than 5 entries', (tester) async {
      final entries = generateEntries(8);
      await tester.pumpWidget(buildWidget(entries));
      await tester.pumpAndSettle();

      expect(find.text('View all'), findsOneWidget);
    });

    testWidgets('does not show View all when 5 or fewer entries',
        (tester) async {
      final entries = generateEntries(3);
      await tester.pumpWidget(buildWidget(entries));
      await tester.pumpAndSettle();

      expect(find.text('View all'), findsNothing);
    });

    testWidgets('shows Leaderboard header', (tester) async {
      final entries = generateEntries(3);
      await tester.pumpWidget(buildWidget(entries));
      await tester.pumpAndSettle();

      expect(find.text('Leaderboard'), findsOneWidget);
    });

    testWidgets('shows points for each entry', (tester) async {
      final entries = generateEntries(3);
      await tester.pumpWidget(buildWidget(entries));
      await tester.pumpAndSettle();

      expect(find.text('100 pts'), findsOneWidget);
      expect(find.text('90 pts'), findsOneWidget);
      expect(find.text('80 pts'), findsOneWidget);
    });

    testWidgets('shows nothing for empty list', (tester) async {
      await tester.pumpWidget(buildWidget([]));
      await tester.pumpAndSettle();

      expect(find.text('Leaderboard'), findsNothing);
    });

    testWidgets('shows loading indicator initially', (tester) async {
      // Use a Completer that never completes to keep loading state
      final completer = Completer<List<LeaderboardEntryModel>>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            leaderboardProvider(testGroupId).overrideWith(
              (ref) => completer.future,
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: MiniLeaderboard(groupId: testGroupId),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
