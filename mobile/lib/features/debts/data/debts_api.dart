import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/send.dart';
import '../../../core/format/months.dart';
import 'open_debt.dart';

final _log = Logger('DebtsApi');

class DebtsApi {
  DebtsApi(this._dio);

  final Dio _dio;

  /// Datoriile deschise ale gospodăriei (cele mai noi cheltuieli primele).
  Future<List<OpenDebt>> fetchOpen() async {
    _log.fine('Cer datoriile deschise');
    final response = await sendRequest(
      () => _dio.get<Map<String, dynamic>>('expenses/debts/'),
    );
    return (response.data!['debts'] as List<dynamic>)
        .map((item) => OpenDebt.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Marchează datoria ca întoarsă cu [amount] (cel mult suma ei) la data [date].
  Future<void> settle(
    String id, {
    required String amount,
    required DateTime date,
  }) async {
    _log.fine('Întorc datoria $id la ${formatApiDate(date)}');
    await sendRequest(
      () => _dio.post<void>(
        'expenses/debts/$id/settle/',
        data: {'amount': amount, 'date': formatApiDate(date)},
      ),
    );
  }

  Future<void> cancel(String id) async {
    _log.fine('Anulez datoria $id');
    await sendRequest(() => _dio.post<void>('expenses/debts/$id/cancel/'));
  }
}

final debtsApiProvider = Provider<DebtsApi>(
  (ref) => DebtsApi(ref.watch(apiClientProvider)),
);
