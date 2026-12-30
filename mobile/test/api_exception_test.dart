import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/api/api_exception.dart';

final _request = RequestOptions(path: 'auth/token/login/');

DioException badResponse(int statusCode, Object? data) => DioException(
  requestOptions: _request,
  type: DioExceptionType.badResponse,
  response: Response(
    requestOptions: _request,
    statusCode: statusCode,
    data: data,
  ),
);

void main() {
  test('{"detail": ...} devine mesajul erorii', () {
    final error = ApiException.fromDio(
      badResponse(403, {'detail': 'Nu ai permisiunea.'}),
    );

    expect(error.message, 'Nu ai permisiunea.');
    expect(error.statusCode, 403);
    expect(error.isUnauthorized, isTrue);
  });

  test('non_field_errors devine mesajul general, fără erori pe câmp', () {
    final error = ApiException.fromDio(
      badResponse(400, {
        'non_field_errors': ['Nume de utilizator sau parolă greșită.'],
      }),
    );

    expect(error.message, 'Nume de utilizator sau parolă greșită.');
    expect(error.fieldErrors, isEmpty);
    expect(error.isUnauthorized, isFalse);
  });

  test('erorile pe câmp sunt păstrate pe câmp', () {
    final error = ApiException.fromDio(
      badResponse(400, {
        'username': ['Câmpul este obligatoriu.'],
        'password': ['Câmpul este obligatoriu.'],
      }),
    );

    expect(error.fieldErrors.keys, containsAll(['username', 'password']));
    expect(error.fieldErrors['username'], ['Câmpul este obligatoriu.']);
    expect(error.message, 'Câmpul este obligatoriu.');
  });

  test('eroare 5xx → mesaj generic de server', () {
    final error = ApiException.fromDio(badResponse(500, '<html>'));

    expect(error.message, 'Eroare pe server. Încearcă mai târziu.');
    expect(error.statusCode, 500);
  });

  test('fără răspuns (rețea) → mesaj de conexiune, fără cod', () {
    final error = ApiException.fromDio(
      DioException(
        requestOptions: _request,
        type: DioExceptionType.connectionError,
      ),
    );

    expect(error.message, 'Nu se poate conecta la server.');
    expect(error.statusCode, isNull);
    expect(error.isUnauthorized, isFalse);
  });

  test('timeout → mesajul „serverul nu răspunde”', () {
    final error = ApiException.fromDio(
      DioException(
        requestOptions: _request,
        type: DioExceptionType.receiveTimeout,
      ),
    );

    expect(error.message, 'Serverul nu răspunde. Încearcă din nou.');
  });

  test('erorile pe rânduri nu devin text urât; corpul rămâne în data', () {
    final error = ApiException.fromDio(
      badResponse(400, {
        'debts': [
          {},
          {
            'amount': ['Acest câmp nu poate fi gol.'],
          },
        ],
      }),
    );

    expect(error.fieldErrors, isEmpty);
    expect(error.message, 'Verifică datele introduse.');
    expect((error.data! as Map)['debts'], isA<List<dynamic>>());
  });
}
