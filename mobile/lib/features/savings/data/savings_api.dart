import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/send.dart';
import 'savings_entry.dart';

final _log = Logger('SavingsApi');

/// Economiile gospodăriei — toate apelurile sunt doar pentru admin (serverul răspunde 403 altfel).
class SavingsApi {
  SavingsApi(this._dio);

  final Dio _dio;

  Future<SavingsOverview> fetch() async {
    _log.fine('Cer economiile');
    final response = await sendRequest(
      () => _dio.get<Map<String, dynamic>>('savings/'),
    );
    return SavingsOverview.fromJson(response.data!);
  }

  Future<SavingsEntry> create(SavingsEntryInput input) async {
    _log.fine('Adaug o operațiune (${input.kind.name})');
    final response = await sendRequest(
      () => _dio.post<Map<String, dynamic>>('savings/', data: input.toJson()),
    );
    return SavingsEntry.fromJson(response.data!);
  }

  Future<SavingsEntry> update(String id, SavingsEntryInput input) async {
    _log.fine('Editez operațiunea $id');
    final response = await sendRequest(
      () => _dio.patch<Map<String, dynamic>>(
        'savings/$id/',
        data: input.toJson(),
      ),
    );
    return SavingsEntry.fromJson(response.data!);
  }

  Future<void> delete(String id) async {
    _log.fine('Șterg operațiunea $id');
    await sendRequest(() => _dio.delete<void>('savings/$id/'));
  }
}

final savingsApiProvider = Provider<SavingsApi>(
  (ref) => SavingsApi(ref.watch(apiClientProvider)),
);
