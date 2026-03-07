import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants.dart';

class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!kDevMode) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final token = await user.getIdToken();
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (!kDevMode && err.response?.statusCode == 401) {
      FirebaseAuth.instance.currentUser?.getIdToken(true);
    }
    handler.next(err);
  }
}
