import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'user.dart';

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Future<({String token, User user})> login({
    required String username,
    required String password,
  }) async {
    final response = await _send(
      () => _dio.post<Map<String, dynamic>>(
        'auth/token/login/',
        data: {'username': username, 'password': password},
      ),
    );
    final data = response.data!;
    return (
      token: data['token'] as String,
      user: User.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<void> logout() async {
    await _send(() => _dio.post<void>('auth/token/logout/'));
  }

  Future<User> fetchMe() async {
    final response = await _send(
      () => _dio.get<Map<String, dynamic>>('auth/me/'),
    );
    return User.fromJson(response.data!);
  }

  Future<Response<T>> _send<T>(Future<Response<T>> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(apiClientProvider)),
);
