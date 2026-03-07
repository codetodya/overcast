import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';
import 'package:overcast/features/leaderboard/providers/leaderboard_provider.dart';
import 'package:overcast/features/leaderboard/widgets/leaderboard_podium.dart';
import 'package:overcast/features/leaderboard/widgets/leaderboard_tile.dart';

class LeaderboardScreen extends ConsumerWidget {
  final String groupId;

  const LeaderboardScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider(groupId));

    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: leaderboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _buildError(context, ref, error),
        data: (entries) => _buildContent(context, ref, entries),
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object error) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(error.toString()),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => ref.invalidate(leaderboardProvider(groupId)),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<LeaderboardEntryModel> entries,
  ) {
    final topThree = entries.take(3).toList();
    final remaining = entries.length > 3 ? entries.sublist(3) : [];

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(leaderboardProvider(groupId));
        await ref.read(leaderboardProvider(groupId).future);
      },
      child: CustomScrollView(
        slivers: [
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
          if (entries.isEmpty)
            const SliverFillRemaining(
              child: Center(child: Text('No scores yet')),
            ),
        ],
      ),
    );
  }
}
