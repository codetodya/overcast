import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:overcast/core/theme.dart';
import 'package:overcast/features/groups/models/group_model.dart';
import 'package:overcast/features/groups/widgets/group_card.dart';

void main() {
  Widget buildWidget(GroupModel group) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: GroupCard(group: group),
      ),
    );
  }

  group('GroupCard', () {
    testWidgets('shows group name', (tester) async {
      final group = GroupModel(
        id: 'g1',
        name: 'Test Group',
        inviteCode: 'ABC123',
        createdBy: 'u1',
        createdAt: DateTime(2026, 3, 1),
      );

      await tester.pumpWidget(buildWidget(group));

      expect(find.text('Test Group'), findsOneWidget);
    });

    testWidgets('shows invite code', (tester) async {
      final group = GroupModel(
        id: 'g1',
        name: 'Test Group',
        inviteCode: 'XYZ789',
        createdBy: 'u1',
        createdAt: DateTime(2026, 3, 1),
      );

      await tester.pumpWidget(buildWidget(group));

      expect(find.text('Code: XYZ789'), findsOneWidget);
    });

    testWidgets('shows first letter of group name as avatar', (tester) async {
      final group = GroupModel(
        id: 'g1',
        name: 'My Group',
        inviteCode: 'ABC123',
        createdBy: 'u1',
        createdAt: DateTime(2026, 3, 1),
      );

      await tester.pumpWidget(buildWidget(group));

      expect(find.text('M'), findsOneWidget);
    });

    testWidgets('shows chevron right icon', (tester) async {
      final group = GroupModel(
        id: 'g1',
        name: 'Test Group',
        inviteCode: 'ABC123',
        createdBy: 'u1',
        createdAt: DateTime(2026, 3, 1),
      );

      await tester.pumpWidget(buildWidget(group));

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('renders as a Card widget', (tester) async {
      final group = GroupModel(
        id: 'g1',
        name: 'Test Group',
        inviteCode: 'ABC123',
        createdBy: 'u1',
        createdAt: DateTime(2026, 3, 1),
      );

      await tester.pumpWidget(buildWidget(group));

      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('has an InkWell for tap interaction', (tester) async {
      final group = GroupModel(
        id: 'g1',
        name: 'Test Group',
        inviteCode: 'ABC123',
        createdBy: 'u1',
        createdAt: DateTime(2026, 3, 1),
      );

      await tester.pumpWidget(buildWidget(group));

      expect(find.byType(InkWell), findsOneWidget);
    });
  });
}
