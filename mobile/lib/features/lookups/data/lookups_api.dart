import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/send.dart';
import 'lookups.dart';

final _log = Logger('LookupsApi');

class LookupsApi {
  LookupsApi(this._dio);

  final Dio _dio;

  /// Toate categoriile gospodăriei (active și dezactivate); filtrarea o face formularul.
  Future<List<Category>> fetchCategories() async {
    _log.fine('Cer categoriile');
    final response = await sendRequest(
      () => _dio.get<List<dynamic>>('categories/'),
    );
    return response.data!
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Subcategory>> fetchSubcategories(String categoryId) async {
    _log.fine('Cer subcategoriile categoriei $categoryId');
    final response = await sendRequest(
      () => _dio.get<List<dynamic>>('categories/$categoryId/subcategories/'),
    );
    return response.data!
        .map((item) => Subcategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Toate sursele de venit (active și dezactivate); filtrarea o face formularul.
  Future<List<IncomeSource>> fetchIncomeSources() async {
    _log.fine('Cer sursele de venit');
    final response = await sendRequest(
      () => _dio.get<List<dynamic>>('income-sources/'),
    );
    return response.data!
        .map((item) => IncomeSource.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Membrii gospodăriei curente (din `households/current/`).
  Future<List<Member>> fetchMembers() async {
    _log.fine('Cer membrii gospodăriei');
    final response = await sendRequest(
      () => _dio.get<Map<String, dynamic>>('households/current/'),
    );
    return (response.data!['members'] as List<dynamic>)
        .map((item) => Member.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

final lookupsApiProvider = Provider<LookupsApi>(
  (ref) => LookupsApi(ref.watch(apiClientProvider)),
);
