import 'package:flutter/material.dart';

import 'package:overcast/core/theme.dart';
import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';

class LeaderboardPodium extends StatelessWidget {
  final List<LeaderboardEntryModel> topThree;

  const LeaderboardPodium({super.key, required this.topThree});

  @override
  Widget build(BuildContext context) {
    if (topThree.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.primaryGreen,
            AppTheme.primaryGreen.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (topThree.length > 1) _buildPodiumSlot(topThree[1], 2),
          const SizedBox(width: 8),
          if (topThree.isNotEmpty) _buildPodiumSlot(topThree[0], 1),
          const SizedBox(width: 8),
          if (topThree.length > 2) _buildPodiumSlot(topThree[2], 3),
        ],
      ),
    );
  }

  Widget _buildPodiumSlot(LeaderboardEntryModel entry, int rank) {
    final height = _podiumHeight(rank);
    final color = _podiumColor(rank);

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPodiumAvatar(entry, color),
          const SizedBox(height: 6),
          _buildPodiumName(entry),
          const SizedBox(height: 2),
          _buildPodiumPoints(entry),
          const SizedBox(height: 8),
          _buildPodiumBar(rank, height, color),
        ],
      ),
    );
  }

  Widget _buildPodiumAvatar(LeaderboardEntryModel entry, Color color) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 3),
      ),
      child: entry.avatarUrl != null && entry.avatarUrl!.isNotEmpty
          ? CircleAvatar(
              radius: 24,
              backgroundImage: NetworkImage(entry.avatarUrl!),
            )
          : CircleAvatar(
              radius: 24,
              backgroundColor: Colors.white,
              child: Text(
                entry.displayName.isNotEmpty
                    ? entry.displayName[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
    );
  }

  Widget _buildPodiumName(LeaderboardEntryModel entry) {
    return Text(
      entry.displayName,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildPodiumPoints(LeaderboardEntryModel entry) {
    return Text(
      '${entry.totalPoints.toInt()} pts',
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.8),
        fontSize: 11,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildPodiumBar(int rank, double height, Color color) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
        border: Border(top: BorderSide(color: color, width: 3)),
      ),
      alignment: Alignment.center,
      child: Text(
        '$rank',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
    );
  }

  double _podiumHeight(int rank) {
    switch (rank) {
      case 1:
        return 80;
      case 2:
        return 60;
      case 3:
        return 45;
      default:
        return 40;
    }
  }

  Color _podiumColor(int rank) {
    switch (rank) {
      case 1:
        return AppTheme.gold;
      case 2:
        return AppTheme.silver;
      case 3:
        return AppTheme.bronze;
      default:
        return Colors.grey;
    }
  }
}
