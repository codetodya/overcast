import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/core/api/api_client.dart';
import 'package:overcast/core/api/api_exceptions.dart';
import 'package:overcast/features/match/models/match_model.dart';

class MatchRepository {
  final Dio _dio;

  MatchRepository(this._dio);

  Future<List<MatchModel>> getMatches() async {
    try {
      final response = await _dio.get('/api/matches');
      final matches = response.data['matches'] as List<dynamic>;
      return matches
          .map((m) => MatchModel.fromJson(m as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<MatchModel> getMatch(String matchId) async {
    try {
      final response = await _dio.get('/api/matches/$matchId');
      return MatchModel.fromJson(
        response.data['match'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  ApiException _handleError(DioException e) {
    final statusCode = e.response?.statusCode;
    final message =
        (e.response?.data is Map)
            ? (e.response!.data['error'] as String? ?? e.message ?? 'Unknown')
            : (e.message ?? 'Unknown error');

    if (statusCode == 401) {
      return UnauthorizedException(message);
    }
    return ApiException(message, statusCode: statusCode);
  }
}

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepository(ref.watch(dioProvider));
});
