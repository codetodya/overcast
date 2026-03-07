import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/features/match/providers/match_ws_provider.dart';
import 'package:overcast/features/prediction/providers/countdown_provider.dart';
import 'package:overcast/features/prediction/providers/prediction_provider.dart';
import 'package:overcast/features/prediction/repositories/prediction_repository.dart';
import 'package:overcast/features/prediction/widgets/countdown_timer.dart';

class OverPredictionCard extends ConsumerStatefulWidget {
  final String matchId;
  final String groupId;

  const OverPredictionCard({
    super.key,
    required this.matchId,
    required this.groupId,
  });

  @override
  ConsumerState<OverPredictionCard> createState() =>
      _OverPredictionCardState();
}

class _OverPredictionCardState extends ConsumerState<OverPredictionCard> {
  double _sliderValue = 6;
  bool _submitting = false;
  int? _lastResetOver;

  @override
  Widget build(BuildContext context) {
    final matchState = ref.watch(matchWsProvider(widget.matchId));
    final countdown = ref.watch(countdownProvider);
    final predictionsAsync = ref.watch(predictionsProvider(widget.matchId));

    return matchState.when(
      loading: () => const SizedBox.shrink(),
      error: (err, _) => const SizedBox.shrink(),
      data: (state) {
        final currentOver = state.currentOver.truncate();
        final predictionOver = currentOver + 2;

        // Reset countdown when a new over begins.
        if (_lastResetOver != currentOver) {
          _lastResetOver = currentOver;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(countdownProvider.notifier).reset();
            setState(() => _sliderValue = 6);
          });
        }

        final isLive = state.status == 'LIVE';
        final alreadySubmitted = predictionsAsync.whenOrNull(
              data: (preds) => preds.any(
                (p) =>
                    p.predictionType == 'OVER' &&
                    p.overNumber == predictionOver,
              ),
            ) ??
            false;

        final expired = countdown <= 0;
        final canSubmit =
            isLive && !alreadySubmitted && !expired && !_submitting;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, predictionOver, countdown),
                const SizedBox(height: 16),
                if (alreadySubmitted)
                  _buildSubmittedBanner()
                else if (!isLive)
                  _buildStatusText('Match is not live')
                else if (expired)
                  _buildStatusText('Window expired for this over')
                else
                  _buildSliderForm(canSubmit, predictionOver),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    int predictionOver,
    int countdown,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Over $predictionOver Prediction',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                'Predict runs for over $predictionOver',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ),
        ),
        CountdownTimer(remainingSeconds: countdown),
      ],
    );
  }

  Widget _buildSubmittedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
          const SizedBox(width: 8),
          Text(
            'Prediction submitted',
            style: TextStyle(
              color: Colors.green.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusText(String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(text, style: const TextStyle(color: Colors.grey)),
      ),
    );
  }

  Widget _buildSliderForm(bool canSubmit, int predictionOver) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('0'),
            Expanded(
              child: Slider(
                value: _sliderValue,
                min: 0,
                max: 36,
                divisions: 36,
                label: _sliderValue.round().toString(),
                onChanged: (v) => setState(() => _sliderValue = v),
              ),
            ),
            const Text('36'),
          ],
        ),
        Text(
          '${_sliderValue.round()} runs',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: canSubmit
                ? () => _submit(predictionOver)
                : null,
            child: _submitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Submit'),
          ),
        ),
      ],
    );
  }

  Future<void> _submit(int overNumber) async {
    setState(() => _submitting = true);
    try {
      final repo = ref.read(predictionRepositoryProvider);
      await repo.submitPrediction(
        groupId: widget.groupId,
        matchId: widget.matchId,
        predictionType: 'OVER',
        overNumber: overNumber,
        predictedValue: _sliderValue.round(),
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
}
