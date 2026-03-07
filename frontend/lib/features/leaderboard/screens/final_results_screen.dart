import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:overcast/core/theme.dart';
import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';
import 'package:overcast/features/leaderboard/providers/leaderboard_provider.dart';
import 'package:overcast/features/leaderboard/widgets/leaderboard_podium.dart';
import 'package:overcast/features/leaderboard/widgets/leaderboard_tile.dart';

class FinalResultsScreen extends ConsumerStatefulWidget {
  final String groupId;

  const FinalResultsScreen({super.key, required this.groupId});

  @override
  ConsumerState<FinalResultsScreen> createState() =>
      _FinalResultsScreenState();
}

class _FinalResultsScreenState extends ConsumerState<FinalResultsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaderboardAsync =
        ref.watch(leaderboardProvider(widget.groupId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Final Results'),
        actions: [
          leaderboardAsync.whenOrNull(
                data: (entries) => IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () => _shareResults(entries),
                ),
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: leaderboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (entries) => _buildResults(context, entries),
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    List<LeaderboardEntryModel> entries,
  ) {
    if (entries.isEmpty) {
      return const Center(child: Text('No results available'));
    }

    final winner = entries.first;
    final topThree = entries.take(3).toList();
    final remaining = entries.length > 3 ? entries.sublist(3) : [];

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildWinnerBanner(context, winner)),
        SliverToBoxAdapter(
          child: LeaderboardPodium(topThree: topThree),
        ),
        if (remaining.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    LeaderboardTile(entry: remaining[index]),
                childCount: remaining.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWinnerBanner(
    BuildContext context,
    LeaderboardEntryModel winner,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      color: AppTheme.surfaceGreen,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Column(
          children: [
            const Icon(
              Icons.emoji_events,
              size: 64,
              color: AppTheme.gold,
            ),
            const SizedBox(height: 12),
            Text(
              'Winner',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.primaryGreen,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              winner.displayName,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '${winner.totalPoints.toInt()} points',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.accentGreen,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareResults(List<LeaderboardEntryModel> entries) {
    final buffer = StringBuffer('CricPredict Final Results\n\n');

    for (final entry in entries) {
      final medal = _medalEmoji(entry.rank);
      buffer.writeln(
        '$medal #${entry.rank} ${entry.displayName} '
        '- ${entry.totalPoints.toInt()} pts',
      );
    }

    buffer.writeln('\nPlay on OverCast!');

    Share.share(buffer.toString());
  }

  String _medalEmoji(int rank) {
    switch (rank) {
      case 1:
        return '1st';
      case 2:
        return '2nd';
      case 3:
        return '3rd';
      default:
        return '  ';
    }
  }
}
