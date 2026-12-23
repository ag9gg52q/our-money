import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Rulează o cerere dio și transformă orice `DioException` în `ApiException`, ca ecranele să
/// primească mereu aceeași eroare, cu mesajul gata tradus.
Future<Response<T>> sendRequest<T>(
  Future<Response<T>> Function() request,
) async {
  try {
    return await request();
  } on DioException catch (error) {
    throw ApiException.fromDio(error);
  }
}
