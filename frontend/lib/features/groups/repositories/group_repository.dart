import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/core/api/api_client.dart';
import 'package:overcast/core/api/api_exceptions.dart';
import 'package:overcast/features/groups/models/group_model.dart';
import 'package:overcast/features/groups/models/member_model.dart';

class GroupRepository {
  final Dio _dio;

  GroupRepository(this._dio);

  Future<GroupModel> createGroup(String name) async {
    try {
      final response = await _dio.post(
        '/api/groups',
        data: {'name': name},
      );
      return GroupModel.fromJson(
        response.data['group'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<GroupModel>> getGroups() async {
    try {
      final response = await _dio.get('/api/groups');
      final groups = response.data['groups'] as List<dynamic>;
      return groups
          .map((g) => GroupModel.fromJson(g as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<GroupModel> getGroup(String id) async {
    try {
      final response = await _dio.get('/api/groups/$id');
      return GroupModel.fromJson(
        response.data['group'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> joinGroup(String groupId, String inviteCode) async {
    try {
      await _dio.post(
        '/api/groups/$groupId/join',
        data: {'invite_code': inviteCode},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> leaveGroup(String groupId) async {
    try {
      await _dio.delete('/api/groups/$groupId/leave');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<MemberModel>> getMembers(String groupId) async {
    try {
      final response = await _dio.get('/api/groups/$groupId/members');
      final members = response.data['members'] as List<dynamic>;
      return members
          .map((m) => MemberModel.fromJson(m as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> removeMember(String groupId, String userId) async {
    try {
      await _dio.delete('/api/groups/$groupId/members/$userId');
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

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return GroupRepository(ref.watch(dioProvider));
});
