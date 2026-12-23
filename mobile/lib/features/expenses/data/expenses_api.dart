import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/send.dart';
import '../../../core/format/months.dart';
import 'expense.dart';

final _log = Logger('ExpensesApi');

class ExpensesApi {
  ExpensesApi(this._dio);

  final Dio _dio;

  /// Cheltuielile unei luni: de la prima la ultima zi, inclusiv.
  Future<ExpenseList> fetchMonth(YearMonth month) async {
    _log.fine('Cer cheltuielile lunii $month');
    final response = await sendRequest(
      () => _dio.get<Map<String, dynamic>>(
        'expenses/',
        queryParameters: {
          'date_from': formatApiDate(month.firstDay),
          'date_to': formatApiDate(month.lastDay),
        },
      ),
    );
    return ExpenseList.fromJson(response.data!);
  }

  Future<Expense> create(ExpenseInput input) async {
    _log.fine('Adaug o cheltuială din ${formatApiDate(input.date)}');
    final response = await sendRequest(
      () => _dio.post<Map<String, dynamic>>('expenses/', data: input.toJson()),
    );
    return Expense.fromJson(response.data!);
  }

  Future<Expense> update(String id, ExpenseInput input) async {
    _log.fine('Editez cheltuiala $id');
    final response = await sendRequest(
      () => _dio.patch<Map<String, dynamic>>(
        'expenses/$id/',
        data: input.toJson(),
      ),
    );
    return Expense.fromJson(response.data!);
  }

  Future<void> delete(String id) async {
    _log.fine('Șterg cheltuiala $id');
    await sendRequest(() => _dio.delete<void>('expenses/$id/'));
  }
}

final expensesApiProvider = Provider<ExpensesApi>(
  (ref) => ExpensesApi(ref.watch(apiClientProvider)),
);
