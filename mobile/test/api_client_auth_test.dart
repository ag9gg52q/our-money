import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/api/api_client.dart';
import 'package:our_money/core/storage/token_storage.dart';

class _NoTokenStorage implements TokenStorage {
  @override
  Future<String?> read() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Adaptor HTTP fals: răspunde la orice cerere cu statusul dat, fără rețea.
class _StatusAdapter implements HttpClientAdapter {
  _StatusAdapter(this.status);

  final int status;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({'detail': 'Neautorizat'}),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

Future<int> _rejectedCalls(int status, String path) async {
  var calls = 0;
  final dio = createApiClient(_NoTokenStorage(), onAuthRejected: () => calls++)
    ..httpClientAdapter = _StatusAdapter(status);
  await expectLater(dio.get<dynamic>(path), throwsA(isA<DioException>()));
  return calls;
}

void main() {
  test('403 pe un endpoint de date → re-verificarea sesiunii', () async {
    expect(await _rejectedCalls(403, 'expenses/'), 1);
    expect(await _rejectedCalls(401, 'categories/'), 1);
  });

  test('403 pe auth/ → fără re-verificare (ar fi o buclă)', () async {
    expect(await _rejectedCalls(403, 'auth/me/'), 0);
  });

  test('alte erori → fără re-verificare', () async {
    expect(await _rejectedCalls(400, 'expenses/'), 0);
    expect(await _rejectedCalls(500, 'expenses/'), 0);
  });
}
