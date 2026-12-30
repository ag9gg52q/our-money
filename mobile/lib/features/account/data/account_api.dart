import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/send.dart';

final _log = Logger('AccountApi');

class AccountApi {
  AccountApi(this._dio);

  final Dio _dio;

  /// Ieșirea din gospodărie. Serverul refuză (400) pentru ultimul membru și pentru
  /// singurul administrator.
  Future<void> leaveHousehold() async {
    _log.fine('Cer ieșirea din gospodărie');
    await sendRequest(() => _dio.post<void>('households/leave/'));
  }
}

final accountApiProvider = Provider<AccountApi>(
  (ref) => AccountApi(ref.watch(apiClientProvider)),
);
