import 'package:flutter/material.dart';

import 'package:overcast/features/prediction/providers/countdown_provider.dart';

class CountdownTimer extends StatelessWidget {
  final int remainingSeconds;

  const CountdownTimer({super.key, required this.remainingSeconds});

  @override
  Widget build(BuildContext context) {
    final progress = remainingSeconds / kOverWindowSeconds;
    final isUrgent = remainingSeconds <= 15;

    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(
              isUrgent ? Colors.red : Colors.green,
            ),
          ),
          Center(
            child: Text(
              '${remainingSeconds}s',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isUrgent ? Colors.red : Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
