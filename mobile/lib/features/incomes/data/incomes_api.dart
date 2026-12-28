import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/send.dart';
import '../../../core/format/months.dart';
import 'income.dart';

final _log = Logger('IncomesApi');

class IncomesApi {
  IncomesApi(this._dio);

  final Dio _dio;

  /// Veniturile unei luni: de la prima la ultima zi, inclusiv.
  Future<IncomeList> fetchMonth(YearMonth month) async {
    _log.fine('Cer veniturile lunii $month');
    final response = await sendRequest(
      () => _dio.get<Map<String, dynamic>>(
        'incomes/',
        queryParameters: {
          'date_from': formatApiDate(month.firstDay),
          'date_to': formatApiDate(month.lastDay),
        },
      ),
    );
    return IncomeList.fromJson(response.data!);
  }

  Future<Income> create(IncomeInput input) async {
    _log.fine('Adaug un venit din ${formatApiDate(input.date)}');
    final response = await sendRequest(
      () => _dio.post<Map<String, dynamic>>('incomes/', data: input.toJson()),
    );
    return Income.fromJson(response.data!);
  }

  Future<Income> update(String id, IncomeInput input) async {
    _log.fine('Editez venitul $id');
    final response = await sendRequest(
      () => _dio.patch<Map<String, dynamic>>(
        'incomes/$id/',
        data: input.toJson(),
      ),
    );
    return Income.fromJson(response.data!);
  }

  Future<void> delete(String id) async {
    _log.fine('Șterg venitul $id');
    await sendRequest(() => _dio.delete<void>('incomes/$id/'));
  }
}

final incomesApiProvider = Provider<IncomesApi>(
  (ref) => IncomesApi(ref.watch(apiClientProvider)),
);
