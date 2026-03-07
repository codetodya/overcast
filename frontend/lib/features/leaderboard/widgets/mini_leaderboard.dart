import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:overcast/core/theme.dart';
import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';
import 'package:overcast/features/leaderboard/providers/leaderboard_provider.dart';

class MiniLeaderboard extends ConsumerWidget {
  final String groupId;

  const MiniLeaderboard({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider(groupId));

    return leaderboardAsync.when(
      loading: () => const Card(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (entries) => _buildCard(context, entries),
    );
  }

  Widget _buildCard(
    BuildContext context,
    List<LeaderboardEntryModel> entries,
  ) {
    if (entries.isEmpty) return const SizedBox.shrink();

    final topFive = entries.take(5).toList();

    return GestureDetector(
      onTap: () => context.push('/leaderboard/$groupId'),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const Divider(),
              ...topFive.map((entry) => _buildRow(context, entry)),
              if (entries.length > 5) _buildViewAll(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.leaderboard, color: AppTheme.primaryGreen),
        const SizedBox(width: 8),
        Text(
          'Leaderboard',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const Spacer(),
        const Icon(
          Icons.chevron_right,
          color: Colors.grey,
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, LeaderboardEntryModel entry) {
    final color = _rankColor(entry.rank);
    final isTopThree = entry.rank <= 3;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isTopThree ? color : Colors.grey.shade200,
            ),
            alignment: Alignment.center,
            child: Text(
              '${entry.rank}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isTopThree ? Colors.white : Colors.grey.shade700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              entry.displayName,
              style: const TextStyle(fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${entry.totalPoints.toInt()} pts',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGreen,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewAll(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: Text(
          'View all',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Color _rankColor(int rank) {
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
