import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/core/api/api_client.dart';
import 'package:overcast/features/prediction/models/prediction_model.dart';

final predictionRepositoryProvider = Provider<PredictionRepository>((ref) {
  return PredictionRepository(ref.watch(dioProvider));
});

class PredictionRepository {
  final Dio _dio;

  PredictionRepository(this._dio);

  Future<PredictionModel> submitPrediction({
    required String groupId,
    required String matchId,
    required String predictionType,
    int? overNumber,
    required int predictedValue,
  }) async {
    final body = <String, dynamic>{
      'group_id': groupId,
      'match_id': matchId,
      'prediction_type': predictionType,
      'predicted_value': predictedValue,
    };
    if (overNumber != null) {
      body['over_number'] = overNumber;
    }

    final response = await _dio.post('/api/predictions', data: body);
    final data = response.data['prediction'] as Map<String, dynamic>;
    return PredictionModel.fromJson(data);
  }

  Future<List<PredictionModel>> getPredictions(String matchId) async {
    final response = await _dio.get('/api/matches/$matchId/predictions');
    final list = response.data['predictions'] as List<dynamic>;
    return list
        .map((e) => PredictionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
