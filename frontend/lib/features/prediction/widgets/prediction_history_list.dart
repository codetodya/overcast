import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/features/prediction/providers/prediction_provider.dart';
import 'package:overcast/features/prediction/widgets/prediction_result_tile.dart';

class PredictionHistoryList extends ConsumerWidget {
  final String matchId;

  const PredictionHistoryList({super.key, required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final predictionsAsync = ref.watch(predictionsProvider(matchId));

    return predictionsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
      data: (predictions) {
        if (predictions.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'No predictions yet',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: predictions.length,
          itemBuilder: (context, index) {
            return PredictionResultTile(prediction: predictions[index]);
          },
        );
      },
    );
  }
}
