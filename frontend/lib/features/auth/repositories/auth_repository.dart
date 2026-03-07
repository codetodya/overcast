import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/core/api/api_client.dart';
import 'package:overcast/core/api/api_exceptions.dart';
import 'package:overcast/features/auth/models/user_model.dart';

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<UserModel> verifyToken() async {
    try {
      final response = await _dio.post('/auth/verify');
      return UserModel.fromJson(
        response.data['user'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get('/users/me');
      return UserModel.fromJson(
        response.data['user'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> updateProfile({
    String? displayName,
    String? avatarUrl,
    String? fcmToken,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (displayName != null) body['display_name'] = displayName;
      if (avatarUrl != null) body['avatar_url'] = avatarUrl;
      if (fcmToken != null) body['fcm_token'] = fcmToken;

      final response = await _dio.put('/users/me', data: body);
      return UserModel.fromJson(
        response.data['user'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<WaitlistResponse> joinWaitlist(
    String email, [
    String? referredBy,
  ]) async {
    try {
      final body = <String, dynamic>{'email': email};
      if (referredBy != null) body['referred_by'] = referredBy;

      final response = await _dio.post('/waitlist', data: body);
      return WaitlistResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<WaitlistResponse> getWaitlist(String email) async {
    try {
      final response = await _dio.get(
        '/waitlist',
        queryParameters: {'email': email},
      );
      return WaitlistResponse.fromJson(
        response.data as Map<String, dynamic>,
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

class WaitlistResponse {
  final String id;
  final String email;
  final String referralCode;
  final int position;
  final DateTime signedUpAt;
  final int? total;

  WaitlistResponse({
    required this.id,
    required this.email,
    required this.referralCode,
    required this.position,
    required this.signedUpAt,
    this.total,
  });

  factory WaitlistResponse.fromJson(Map<String, dynamic> json) {
    final w = json['waitlist'] as Map<String, dynamic>;
    return WaitlistResponse(
      id: w['id'] as String,
      email: w['email'] as String,
      referralCode: w['referral_code'] as String,
      position: w['position'] as int,
      signedUpAt: DateTime.parse(w['signed_up_at'] as String),
      total: json['total'] as int?,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(dioProvider));
});
