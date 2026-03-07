import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/features/prediction/models/prediction_model.dart';
import 'package:overcast/features/prediction/repositories/prediction_repository.dart';

final predictionsProvider =
    FutureProvider.autoDispose.family<List<PredictionModel>, String>(
  (ref, matchId) {
    final repo = ref.watch(predictionRepositoryProvider);
    return repo.getPredictions(matchId);
  },
);
