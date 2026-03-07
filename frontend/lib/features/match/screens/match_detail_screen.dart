import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/core/theme.dart';
import 'package:overcast/features/groups/providers/groups_provider.dart';
import 'package:overcast/features/match/providers/match_provider.dart';
import 'package:overcast/features/match/providers/match_ws_provider.dart';
import 'package:overcast/features/match/widgets/live_score_header.dart';
import 'package:overcast/features/prediction/widgets/team_total_prediction_card.dart';
import 'package:overcast/features/prediction/widgets/over_prediction_card.dart';
import 'package:overcast/features/leaderboard/widgets/mini_leaderboard.dart';

class MatchDetailScreen extends ConsumerWidget {
  final String matchId;

  const MatchDetailScreen({super.key, required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchAsync = ref.watch(matchDetailProvider(matchId));

    return Scaffold(
      body: matchAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _MatchErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(matchDetailProvider(matchId)),
        ),
        data: (match) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: LiveScoreHeader(match: match),
              ),
              title: Text(
                '${match.teamA} vs ${match.teamB}',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            SliverToBoxAdapter(
              child: _GroupSelectorBar(matchId: matchId),
            ),
            SliverToBoxAdapter(
              child: _PredictionSection(matchId: matchId),
            ),
            SliverToBoxAdapter(
              child: _LeaderboardSection(matchId: matchId),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
          ],
        ),
      ),
    );
  }
}

class _GroupSelectorBar extends ConsumerWidget {
  final String matchId;

  const _GroupSelectorBar({required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsListProvider);
    final selectedGroup = ref.watch(selectedGroupProvider);

    return groupsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (groups) {
        if (groups.isEmpty) return const SizedBox.shrink();

        // Auto-select first group if none selected
        if (selectedGroup == null && groups.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(selectedGroupProvider.notifier).state = groups.first.id;
          });
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Playing as',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: groups.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    final isSelected = group.id == selectedGroup;

                    return _buildChip(
                      context,
                      ref,
                      label: group.name,
                      isSelected: isSelected,
                      onTap: () {
                        ref.read(selectedGroupProvider.notifier).state =
                            group.id;
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChip(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.surfaceGreen,
      checkmarkColor: AppTheme.primaryGreen,
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryGreen : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}

class _PredictionSection extends ConsumerWidget {
  final String matchId;

  const _PredictionSection({required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedGroup = ref.watch(selectedGroupProvider);

    if (selectedGroup == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                'Join a group to make predictions',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Predictions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          TeamTotalPredictionCard(
            matchId: matchId,
            groupId: selectedGroup,
          ),
          const SizedBox(height: 8),
          OverPredictionCard(
            matchId: matchId,
            groupId: selectedGroup,
          ),
        ],
      ),
    );
  }
}

class _LeaderboardSection extends ConsumerWidget {
  final String matchId;

  const _LeaderboardSection({required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedGroup = ref.watch(selectedGroupProvider);

    if (selectedGroup == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Leaderboard',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          MiniLeaderboard(
            groupId: selectedGroup,
          ),
        ],
      ),
    );
  }
}

class _MatchErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _MatchErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
