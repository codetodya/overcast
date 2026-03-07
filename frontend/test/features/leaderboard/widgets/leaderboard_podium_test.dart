import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';
import 'package:overcast/features/leaderboard/widgets/leaderboard_podium.dart';

void main() {
  Widget buildWidget(List<LeaderboardEntryModel> topThree) {
    return MaterialApp(
      home: Scaffold(
        body: LeaderboardPodium(topThree: topThree),
      ),
    );
  }

  const first = LeaderboardEntryModel(
    rank: 1,
    userId: 'u1',
    displayName: 'Alice',
    totalPoints: 200.0,
  );

  const second = LeaderboardEntryModel(
    rank: 2,
    userId: 'u2',
    displayName: 'Bob',
    totalPoints: 150.0,
  );

  const third = LeaderboardEntryModel(
    rank: 3,
    userId: 'u3',
    displayName: 'Charlie',
    totalPoints: 100.0,
  );

  group('LeaderboardPodium', () {
    testWidgets('renders all three names for top 3 entries', (tester) async {
      await tester.pumpWidget(buildWidget([first, second, third]));

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Charlie'), findsOneWidget);
    });

    testWidgets('renders points for top 3 entries', (tester) async {
      await tester.pumpWidget(buildWidget([first, second, third]));

      expect(find.text('200 pts'), findsOneWidget);
      expect(find.text('150 pts'), findsOneWidget);
      expect(find.text('100 pts'), findsOneWidget);
    });

    testWidgets('renders rank numbers on podium bars', (tester) async {
      await tester.pumpWidget(buildWidget([first, second, third]));

      // Rank numbers appear in the podium bars
      // Note: '1', '2', '3' also appear as rank text inside podium bars
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('shows nothing for empty list', (tester) async {
      await tester.pumpWidget(buildWidget([]));

      // SizedBox.shrink is rendered for empty list
      expect(find.text('Alice'), findsNothing);
      expect(find.text('Bob'), findsNothing);
      expect(find.text('Charlie'), findsNothing);
    });

    testWidgets('renders with only one entry', (tester) async {
      await tester.pumpWidget(buildWidget([first]));

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('200 pts'), findsOneWidget);
    });

    testWidgets('renders with two entries', (tester) async {
      await tester.pumpWidget(buildWidget([first, second]));

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Charlie'), findsNothing);
    });

    testWidgets('shows avatar initials when no avatar URL', (tester) async {
      await tester.pumpWidget(buildWidget([first, second, third]));

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
    });
  });
}
