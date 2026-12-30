import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/api/api_exception.dart';
import 'package:our_money/features/expenses/presentation/debt_errors.dart';

ApiException _error(Map<String, dynamic> data) {
  final request = RequestOptions(path: 'expenses/');
  return ApiException.fromDio(
    DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: request, statusCode: 400, data: data),
    ),
  );
}

void main() {
  test('eroare pe toată lista', () {
    final errors = parseDebtErrors(
      _error({
        'debts': ['Datoriile depășesc suma cheltuielii.'],
      }),
    );
    expect(errors.list, 'Datoriile depășesc suma cheltuielii.');
    expect(errors.rows, isEmpty);
  });

  test('erori pe rânduri, după poziție', () {
    final errors = parseDebtErrors(
      _error({
        'debts': [
          {},
          {
            'amount': ['Acest câmp nu poate fi gol.'],
            'debtor': ['Alege un membru sau scrie un nume.'],
          },
        ],
      }),
    );
    expect(errors.list, isNull);
    expect(errors.rows.keys, [1]);
    expect(errors.rows[1]!['amount'], 'Acest câmp nu poate fi gol.');
    expect(errors.rows[1]!['debtor'], 'Alege un membru sau scrie un nume.');
  });

  test('fără erori de datorii', () {
    expect(parseDebtErrors(null).isEmpty, isTrue);
    expect(
      parseDebtErrors(
        _error({
          'store': ['Acest câmp nu poate fi gol.'],
        }),
      ).isEmpty,
      isTrue,
    );
  });
}
