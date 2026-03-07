import 'package:flutter/material.dart';

import 'package:overcast/features/prediction/models/prediction_model.dart';

class PredictionResultTile extends StatelessWidget {
  final PredictionModel prediction;

  const PredictionResultTile({super.key, required this.prediction});

  @override
  Widget build(BuildContext context) {
    final isOver = prediction.predictionType == 'OVER';
    final label = isOver
        ? 'Over ${prediction.overNumber}'
        : 'Team Total';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isOver ? Colors.blue.shade50 : Colors.orange.shade50,
          child: Icon(
            isOver ? Icons.sports_cricket : Icons.scoreboard,
            color: isOver ? Colors.blue : Colors.orange,
            size: 20,
          ),
        ),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('Predicted: ${prediction.predictedValue} runs'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: prediction.pointsAwarded > 0
                ? Colors.green.shade50
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '${prediction.pointsAwarded} pts',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: prediction.pointsAwarded > 0
                  ? Colors.green.shade700
                  : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}
