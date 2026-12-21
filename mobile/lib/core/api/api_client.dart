import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../config.dart';
import '../storage/token_storage.dart';

final _log = Logger('ApiClient');

const _startedAtKey = 'startedAt';

Dio createApiClient(TokenStorage tokenStorage) {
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
  (ref) => createApiClient(ref.watch(tokenStorageProvider)),
);
