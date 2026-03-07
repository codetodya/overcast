import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:overcast/features/match/models/match_state_model.dart';
import 'package:overcast/features/match/providers/match_ws_provider.dart';
import 'package:overcast/features/prediction/models/prediction_model.dart';
import 'package:overcast/features/prediction/providers/prediction_provider.dart';
import 'package:overcast/features/prediction/widgets/team_total_prediction_card.dart';

void main() {
  const testMatchId = 'WC2026-FINAL-001';
  const testGroupId = 'g1';

  final scheduledState = MatchStateModel(
    matchId: testMatchId,
    status: 'SCHEDULED',
    currentOver: 0.0,
    score: '0/0',
    lastOverRuns: 0,
  );

  Widget buildWidget({
    MatchStateModel? matchState,
    List<PredictionModel>? predictions,
  }) {
    final state = matchState ?? scheduledState;
    final preds = predictions ?? <PredictionModel>[];

    return ProviderScope(
      overrides: [
        matchWsProvider(testMatchId)
            .overrideWith((ref) => Stream.value(state)),
        predictionsProvider(testMatchId)
            .overrideWith((ref) => Future.value(preds)),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: TeamTotalPredictionCard(
              matchId: testMatchId,
              groupId: testGroupId,
            ),
          ),
        ),
      ),
    );
  }

  group('TeamTotalPredictionCard', () {
    testWidgets('renders Team Total Prediction title', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.text('Team Total Prediction'), findsOneWidget);
    });

    testWidgets('shows two text fields when not yet submitted', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('Team A Score'), findsOneWidget);
      expect(find.text('Team B Score'), findsOneWidget);
    });

    testWidgets('shows submit button', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ElevatedButton, 'Submit Prediction'),
          findsOneWidget);
    });

    testWidgets('shows submitted view when prediction already exists',
        (tester) async {
      final existingPrediction = PredictionModel(
        id: 'p1',
        userId: 'u1',
        groupId: testGroupId,
        matchId: testMatchId,
        predictionType: 'TEAM_TOTAL',
        predictedValue: 180045,
        pointsAwarded: 25,
        submittedAt: DateTime.now(),
      );

      await tester.pumpWidget(buildWidget(
        predictions: [existingPrediction],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Prediction submitted'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('shows Window closed when match is not scheduled',
        (tester) async {
      final liveState = MatchStateModel(
        matchId: testMatchId,
        status: 'LIVE',
        currentOver: 5.0,
        score: '45/2',
        lastOverRuns: 8,
      );

      await tester.pumpWidget(buildWidget(matchState: liveState));
      await tester.pumpAndSettle();

      expect(find.text('Window closed'), findsOneWidget);
    });
  });
}
