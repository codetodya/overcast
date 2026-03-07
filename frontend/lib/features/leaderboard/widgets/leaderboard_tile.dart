import 'package:flutter/material.dart';

import 'package:overcast/core/theme.dart';
import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';

class LeaderboardTile extends StatelessWidget {
  final LeaderboardEntryModel entry;

  const LeaderboardTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            _buildRankBadge(context),
            const SizedBox(width: 12),
            _buildAvatar(),
            const SizedBox(width: 12),
            Expanded(child: _buildName(context)),
            _buildPoints(context),
          ],
        ),
      ),
    );
  }

  Widget _buildRankBadge(BuildContext context) {
    final color = _rankColor;
    final isTopThree = entry.rank <= 3;

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isTopThree ? color : Colors.grey.shade200,
      ),
      alignment: Alignment.center,
      child: Text(
        '${entry.rank}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: isTopThree ? Colors.white : Colors.grey.shade700,
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    if (entry.avatarUrl != null && entry.avatarUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: 18,
        backgroundImage: NetworkImage(entry.avatarUrl!),
      );
    }
    return CircleAvatar(
      radius: 18,
      backgroundColor: AppTheme.surfaceGreen,
      child: Text(
        entry.displayName.isNotEmpty
            ? entry.displayName[0].toUpperCase()
            : '?',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryGreen,
        ),
      ),
    );
  }

  Widget _buildName(BuildContext context) {
    return Text(
      entry.displayName,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildPoints(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        '${entry.totalPoints.toInt()} pts',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryGreen,
        ),
      ),
    );
  }

  Color get _rankColor {
    switch (entry.rank) {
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
