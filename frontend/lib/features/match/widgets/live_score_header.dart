import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/core/theme.dart';
import 'package:overcast/features/match/models/match_model.dart';
import 'package:overcast/features/match/providers/match_ws_provider.dart';
import 'package:overcast/features/match/widgets/match_status_badge.dart';

class LiveScoreHeader extends ConsumerWidget {
  final MatchModel match;

  const LiveScoreHeader({super.key, required this.match});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wsAsync = ref.watch(matchWsProvider(match.id));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryGreen, Color(0xFF2E7D32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: wsAsync.when(
        loading: () => _buildContent(
          context,
          status: match.status,
          score: '--',
          currentOver: match.currentOver,
          lastOverRuns: null,
        ),
        error: (_, __) => _buildContent(
          context,
          status: match.status,
          score: '--',
          currentOver: match.currentOver,
          lastOverRuns: null,
        ),
        data: (state) => _buildContent(
          context,
          status: state.status,
          score: state.score,
          currentOver: state.currentOver,
          lastOverRuns: state.lastOverRuns,
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required String status,
    required String score,
    required double currentOver,
    required int? lastOverRuns,
  }) {
    return Column(
      children: [
        _buildTeamRow(context, score),
        const SizedBox(height: 12),
        MatchStatusBadge(status: status),
        const SizedBox(height: 8),
        _buildOverInfo(context, currentOver, lastOverRuns),
      ],
    );
  }

  Widget _buildTeamRow(BuildContext context, String score) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            match.teamA,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            score,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        Expanded(
          child: Text(
            match.teamB,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildOverInfo(
    BuildContext context,
    double currentOver,
    int? lastOverRuns,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Over: ${currentOver.toStringAsFixed(1)}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
        ),
        if (lastOverRuns != null) ...[
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Last over: $lastOverRuns runs',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
            ),
          ),
        ],
      ],
    );
  }
}
