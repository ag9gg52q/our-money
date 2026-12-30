import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../config.dart';
import '../storage/token_storage.dart';

final _log = Logger('ApiClient');

const _startedAtKey = 'startedAt';

/// Ce se face când serverul respinge token-ul (401 / 403) pe un endpoint de date.
/// Implicit nimic; `main.dart` îl leagă de `AuthController.handleAuthError()`. Stă aici, în `core/`,
/// ca nucleul să nu depindă de `features/auth` (care depinde, la rândul lui, de clientul API).
final onAuthRejectedProvider = Provider<void Function()>((ref) => () {});

/// Căile de autentificare nu declanșează re-verificarea: `handleAuthError()` cheamă chiar
/// `auth/me/`, iar un 403 de acolo ar porni o buclă.
bool shouldRecheckSession(RequestOptions request, int? status) =>
    (status == 401 || status == 403) && !request.path.startsWith('auth/');

Dio createApiClient(
  TokenStorage tokenStorage, {
  void Function()? onAuthRejected,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: '${AppConfig.apiBaseUrl}${AppConfig.apiPrefix}',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.read();
        if (token != null) {
          options.headers['Authorization'] = 'Token $token';
        }
        options.extra[_startedAtKey] = DateTime.now();
        handler.next(options);
      },
      onResponse: (response, handler) {
        final request = response.requestOptions;
        _log.fine(
          '${request.method} ${request.path} → ${response.statusCode} '
          '(${_elapsedMs(request)} ms)',
        );
        handler.next(response);
      },
      onError: (error, handler) {
        final request = error.requestOptions;
        final status = error.response?.statusCode;
        final summary =
            '${request.method} ${request.path} → ${status ?? error.type.name} '
            '(${_elapsedMs(request)} ms)';
        if (status != null && status < 500) {
          _log.warning(summary);
        } else {
          _log.severe(summary);
        }
        if (onAuthRejected != null && shouldRecheckSession(request, status)) {
          _log.warning(
            'Cerere respinsă ($status) pe ${request.path}; re-verific sesiunea.',
          );
          onAuthRejected();
        }
        handler.next(error);
      },
    ),
  );
  return dio;
}

int _elapsedMs(RequestOptions request) {
  final startedAt = request.extra[_startedAtKey] as DateTime?;
  if (startedAt == null) return 0;
  return DateTime.now().difference(startedAt).inMilliseconds;
}

final apiClientProvider = Provider<Dio>(
  (ref) => createApiClient(
    ref.watch(tokenStorageProvider),
    // Citit abia la momentul erorii, nu la construcție.
    onAuthRejected: () => ref.read(onAuthRejectedProvider)(),
  ),
);
