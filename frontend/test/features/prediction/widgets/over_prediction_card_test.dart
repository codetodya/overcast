import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:overcast/features/match/models/match_state_model.dart';
import 'package:overcast/features/match/providers/match_ws_provider.dart';
import 'package:overcast/features/prediction/models/prediction_model.dart';
import 'package:overcast/features/prediction/providers/countdown_provider.dart';
import 'package:overcast/features/prediction/providers/prediction_provider.dart';
import 'package:overcast/features/prediction/widgets/over_prediction_card.dart';

void main() {
  const testMatchId = 'WC2026-FINAL-001';
  const testGroupId = 'g1';

  final liveState = MatchStateModel(
    matchId: testMatchId,
    status: 'LIVE',
    currentOver: 5.0,
    score: '45/2',
    lastOverRuns: 8,
  );

  Widget buildWidget({
    MatchStateModel? matchState,
    List<PredictionModel>? predictions,
    int countdown = 60,
  }) {
    final state = matchState ?? liveState;
    final preds = predictions ?? <PredictionModel>[];

    return ProviderScope(
      overrides: [
        matchWsProvider(testMatchId)
            .overrideWith((ref) => Stream.value(state)),
        predictionsProvider(testMatchId)
            .overrideWith((ref) => Future.value(preds)),
        countdownProvider.overrideWith((ref) {
          return FixedCountdownNotifier(countdown);
        }),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: OverPredictionCard(
              matchId: testMatchId,
              groupId: testGroupId,
            ),
          ),
        ),
      ),
    );
  }

  group('OverPredictionCard', () {
    testWidgets('renders Over Prediction title with correct over number',
        (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      // currentOver is 5, so prediction is for over 7 (currentOver.truncate() + 2)
      expect(find.text('Over 7 Prediction'), findsOneWidget);
    });

    testWidgets('shows slider during live match', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('shows runs label with default slider value', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.text('6 runs'), findsOneWidget);
    });

    testWidgets('shows submit button during live match', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ElevatedButton, 'Submit'), findsOneWidget);
    });

    testWidgets('shows Match is not live when status is not LIVE',
        (tester) async {
      final scheduledState = MatchStateModel(
        matchId: testMatchId,
        status: 'SCHEDULED',
        currentOver: 0.0,
        score: '0/0',
        lastOverRuns: 0,
      );

      await tester.pumpWidget(buildWidget(matchState: scheduledState));
      await tester.pumpAndSettle();

      expect(find.text('Match is not live'), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
    });

    testWidgets('shows Window expired when countdown is 0', (tester) async {
      await tester.pumpWidget(buildWidget(countdown: 0));
      await tester.pumpAndSettle();

      expect(find.text('Window expired for this over'), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
    });
  });
}

/// A fixed countdown notifier that does not start a timer, for testing.
class FixedCountdownNotifier extends CountdownNotifier {
  FixedCountdownNotifier(int value) : super() {
    state = value;
  }

  @override
  void reset() {
    // no-op in tests
  }
}
