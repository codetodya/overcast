import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:overcast/features/prediction/widgets/countdown_timer.dart';

void main() {
  Widget buildWidget(int remainingSeconds) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: CountdownTimer(remainingSeconds: remainingSeconds),
        ),
      ),
    );
  }

  group('CountdownTimer', () {
    testWidgets('displays remaining seconds', (tester) async {
      await tester.pumpWidget(buildWidget(45));

      expect(find.text('45s'), findsOneWidget);
    });

    testWidgets('displays single digit seconds', (tester) async {
      await tester.pumpWidget(buildWidget(5));

      expect(find.text('5s'), findsOneWidget);
    });

    testWidgets('displays zero seconds', (tester) async {
      await tester.pumpWidget(buildWidget(0));

      expect(find.text('0s'), findsOneWidget);
    });

    testWidgets('shows red color when remaining seconds <= 15', (tester) async {
      await tester.pumpWidget(buildWidget(10));

      final textWidget = tester.widget<Text>(find.text('10s'));
      final style = textWidget.style!;
      expect(style.color, Colors.red);
    });

    testWidgets('shows red color at exactly 15 seconds', (tester) async {
      await tester.pumpWidget(buildWidget(15));

      final textWidget = tester.widget<Text>(find.text('15s'));
      final style = textWidget.style!;
      expect(style.color, Colors.red);
    });

    testWidgets('shows green color when remaining seconds > 15', (tester) async {
      await tester.pumpWidget(buildWidget(30));

      final textWidget = tester.widget<Text>(find.text('30s'));
      final style = textWidget.style!;
      expect(style.color, Colors.green);
    });

    testWidgets('contains a CircularProgressIndicator', (tester) async {
      await tester.pumpWidget(buildWidget(45));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('CircularProgressIndicator is red when urgent', (tester) async {
      await tester.pumpWidget(buildWidget(10));

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      final animation = indicator.valueColor as AlwaysStoppedAnimation<Color>;
      expect(animation.value, Colors.red);
    });

    testWidgets('CircularProgressIndicator is green when not urgent',
        (tester) async {
      await tester.pumpWidget(buildWidget(50));

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      final animation = indicator.valueColor as AlwaysStoppedAnimation<Color>;
      expect(animation.value, Colors.green);
    });
  });
}
