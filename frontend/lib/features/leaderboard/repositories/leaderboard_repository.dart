import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/core/api/api_client.dart';
import 'package:overcast/core/api/api_exceptions.dart';
import 'package:overcast/features/leaderboard/models/leaderboard_entry_model.dart';

class LeaderboardRepository {
  final Dio _dio;

  LeaderboardRepository(this._dio);

  Future<List<LeaderboardEntryModel>> getLeaderboard(
    String groupId, {
    String? matchId,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (matchId != null) {
        queryParams['match_id'] = matchId;
      }

      final response = await _dio.get(
        '/api/leaderboard/$groupId',
        queryParameters: queryParams,
      );

      final entries = response.data['leaderboard'] as List<dynamic>;
      return entries
          .map((e) =>
              LeaderboardEntryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  ApiException _handleError(DioException e) {
    final statusCode = e.response?.statusCode;
    final message = (e.response?.data is Map)
        ? (e.response!.data['error'] as String? ?? e.message ?? 'Unknown')
        : (e.message ?? 'Unknown error');

    if (statusCode == 401) {
      return UnauthorizedException(message);
    }
    return ApiException(message, statusCode: statusCode);
  }
}

final leaderboardRepositoryProvider = Provider<LeaderboardRepository>((ref) {
  return LeaderboardRepository(ref.watch(dioProvider));
});
