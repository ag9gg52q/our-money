import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/send.dart';
import 'user.dart';

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  Future<({String token, User user})> login({
    required String username,
    required String password,
  }) async {
    final response = await sendRequest(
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
    await sendRequest(() => _dio.post<void>('auth/token/logout/'));
  }

  /// Schimbă parola. Serverul șterge token-ul vechi și întoarce unul nou pentru acest
  /// telefon (care rămâne logat); `null` dacă răspunsul nu conține token.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await sendRequest(
      () => _dio.post<Map<String, dynamic>>(
        'auth/password/',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      ),
    );
    return response.data?['token'] as String?;
  }

  Future<User> fetchMe() async {
    final response = await sendRequest(
      () => _dio.get<Map<String, dynamic>>('auth/me/'),
    );
    return User.fromJson(response.data!);
  }
}

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(apiClientProvider)),
);
