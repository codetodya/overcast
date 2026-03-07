import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/features/prediction/providers/prediction_provider.dart';
import 'package:overcast/features/prediction/repositories/prediction_repository.dart';
import 'package:overcast/features/match/providers/match_ws_provider.dart';

class TeamTotalPredictionCard extends ConsumerStatefulWidget {
  final String matchId;
  final String groupId;

  const TeamTotalPredictionCard({
    super.key,
    required this.matchId,
    required this.groupId,
  });

  @override
  ConsumerState<TeamTotalPredictionCard> createState() =>
      _TeamTotalPredictionCardState();
}

class _TeamTotalPredictionCardState
    extends ConsumerState<TeamTotalPredictionCard> {
  final _teamAController = TextEditingController();
  final _teamBController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _teamAController.dispose();
    _teamBController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final teamAScore = int.tryParse(_teamAController.text);
    final teamBScore = int.tryParse(_teamBController.text);
    if (teamAScore == null || teamBScore == null) return;

    setState(() => _submitting = true);
    try {
      final repo = ref.read(predictionRepositoryProvider);
      await repo.submitPrediction(
        groupId: widget.groupId,
        matchId: widget.matchId,
        predictionType: 'TEAM_TOTAL',
        predictedValue: teamAScore * 1000 + teamBScore,
      );
      ref.invalidate(predictionsProvider(widget.matchId));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final predictionsAsync = ref.watch(predictionsProvider(widget.matchId));
    final matchState = ref.watch(matchWsProvider(widget.matchId));

    final isScheduled = matchState.whenOrNull(
          data: (state) => state.status == 'SCHEDULED',
        ) ??
        true;

    final existing = predictionsAsync.whenOrNull(
      data: (preds) => preds
          .where((p) => p.predictionType == 'TEAM_TOTAL')
          .toList(),
    );

    final alreadySubmitted = existing != null && existing.isNotEmpty;
    final canSubmit = isScheduled && !alreadySubmitted && !_submitting;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Team Total Prediction',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              alreadySubmitted
                  ? 'Prediction submitted'
                  : isScheduled
                      ? 'Predict total scores before toss'
                      : 'Window closed',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (alreadySubmitted)
              _buildSubmittedView(existing)
            else
              _buildInputForm(canSubmit),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmittedView(List<dynamic> predictions) {
    final p = predictions.first;
    final teamA = p.predictedValue ~/ 1000;
    final teamB = p.predictedValue % 1000;

    return Row(
      children: [
        Expanded(
          child: _scoreTile('Team A', '$teamA'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _scoreTile('Team B', '$teamB'),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${p.pointsAwarded} pts',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green.shade700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _scoreTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(
            fontSize: 20, fontWeight: FontWeight.bold,
          )),
        ],
      ),
    );
  }

  Widget _buildInputForm(bool canSubmit) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _teamAController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Team A Score',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _teamBController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Team B Score',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: canSubmit ? _submit : null,
            child: _submitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Submit Prediction'),
          ),
        ),
      ],
    );
  }
}
