import 'package:flutter/material.dart';

class MatchStatusBadge extends StatelessWidget {
  final String status;

  const MatchStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, label) = _statusStyle(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  (Color, String) _statusStyle(String status) {
    return switch (status.toUpperCase()) {
      'SCHEDULED' => (Colors.blue, 'Scheduled'),
      'TOSS' => (Colors.orange, 'Toss'),
      'LIVE' => (Colors.green, 'Live'),
      'INNINGS_BREAK' => (Colors.amber.shade700, 'Innings Break'),
      'COMPLETED' => (Colors.grey, 'Completed'),
      _ => (Colors.grey, status),
    };
  }
}
