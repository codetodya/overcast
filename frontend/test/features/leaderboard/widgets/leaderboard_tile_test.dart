import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:overcast/core/theme.dart';
import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';
import 'package:overcast/features/leaderboard/widgets/leaderboard_tile.dart';

void main() {
  Widget buildWidget(LeaderboardEntryModel entry) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: LeaderboardTile(entry: entry),
      ),
    );
  }

  group('LeaderboardTile', () {
    testWidgets('shows rank number', (tester) async {
      final entry = const LeaderboardEntryModel(
        rank: 4,
        userId: 'u1',
        displayName: 'Alice',
        totalPoints: 100.0,
      );

      await tester.pumpWidget(buildWidget(entry));

      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('shows display name', (tester) async {
      final entry = const LeaderboardEntryModel(
        rank: 1,
        userId: 'u1',
        displayName: 'Alice',
        totalPoints: 100.0,
      );

      await tester.pumpWidget(buildWidget(entry));

      expect(find.text('Alice'), findsOneWidget);
    });

    testWidgets('shows points', (tester) async {
      final entry = const LeaderboardEntryModel(
        rank: 1,
        userId: 'u1',
        displayName: 'Alice',
        totalPoints: 150.0,
      );

      await tester.pumpWidget(buildWidget(entry));

      expect(find.text('150 pts'), findsOneWidget);
    });

    testWidgets('rank 1 gets gold colored circle', (tester) async {
      final entry = const LeaderboardEntryModel(
        rank: 1,
        userId: 'u1',
        displayName: 'Alice',
        totalPoints: 100.0,
      );

      await tester.pumpWidget(buildWidget(entry));

      // Find the rank badge container with gold color
      final containers = tester.widgetList<Container>(find.byType(Container));
      final rankBadge = containers.where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration &&
            decoration.shape == BoxShape.circle) {
          return decoration.color == AppTheme.gold;
        }
        return false;
      });
      expect(rankBadge.isNotEmpty, isTrue);
    });

    testWidgets('rank 2 gets silver colored circle', (tester) async {
      final entry = const LeaderboardEntryModel(
        rank: 2,
        userId: 'u2',
        displayName: 'Bob',
        totalPoints: 80.0,
      );

      await tester.pumpWidget(buildWidget(entry));

      final containers = tester.widgetList<Container>(find.byType(Container));
      final rankBadge = containers.where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration &&
            decoration.shape == BoxShape.circle) {
          return decoration.color == AppTheme.silver;
        }
        return false;
      });
      expect(rankBadge.isNotEmpty, isTrue);
    });

    testWidgets('rank 3 gets bronze colored circle', (tester) async {
      final entry = const LeaderboardEntryModel(
        rank: 3,
        userId: 'u3',
        displayName: 'Charlie',
        totalPoints: 60.0,
      );

      await tester.pumpWidget(buildWidget(entry));

      final containers = tester.widgetList<Container>(find.byType(Container));
      final rankBadge = containers.where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration &&
            decoration.shape == BoxShape.circle) {
          return decoration.color == AppTheme.bronze;
        }
        return false;
      });
      expect(rankBadge.isNotEmpty, isTrue);
    });

    testWidgets('rank beyond 3 gets grey circle', (tester) async {
      final entry = const LeaderboardEntryModel(
        rank: 5,
        userId: 'u5',
        displayName: 'Eve',
        totalPoints: 30.0,
      );

      await tester.pumpWidget(buildWidget(entry));

      final containers = tester.widgetList<Container>(find.byType(Container));
      final rankBadge = containers.where((c) {
        final decoration = c.decoration;
        if (decoration is BoxDecoration &&
            decoration.shape == BoxShape.circle) {
          return decoration.color == Colors.grey.shade200;
        }
        return false;
      });
      expect(rankBadge.isNotEmpty, isTrue);
    });

    testWidgets('shows avatar initial when no avatar URL', (tester) async {
      final entry = const LeaderboardEntryModel(
        rank: 1,
        userId: 'u1',
        displayName: 'Alice',
        totalPoints: 100.0,
      );

      await tester.pumpWidget(buildWidget(entry));

      // The CircleAvatar should show 'A' (first letter of Alice)
      expect(find.text('A'), findsOneWidget);
    });
  });
}
