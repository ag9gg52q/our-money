import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  factory ApiException.fromDio(DioException error) {
    final response = error.response;

    if (response == null) {
      return ApiException(_networkMessage(error.type));
    }

    final statusCode = response.statusCode;
    if (statusCode != null && statusCode >= 500) {
      return ApiException(
        'Eroare pe server. Încearcă mai târziu.',
        statusCode: statusCode,
      );
    }

    final data = response.data;
    if (data is Map<String, dynamic>) {
      final detail = data['detail'];
      if (detail is String) {
        return ApiException(detail, statusCode: statusCode);
      }

      final fieldErrors = <String, List<String>>{};
      data.forEach((field, value) {
        if (value is List && value.isNotEmpty) {
          fieldErrors[field] = value.map((item) => item.toString()).toList();
        }
      });
      if (fieldErrors.isNotEmpty) {
        final general = fieldErrors.remove('non_field_errors');
        final message = general?.first ?? fieldErrors.values.first.first;
        return ApiException(
          message,
          statusCode: statusCode,
          fieldErrors: fieldErrors,
        );
      }
    }

    return ApiException(
      'Cererea nu a putut fi procesată (cod $statusCode).',
      statusCode: statusCode,
    );
  }

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;
  bool get isUnauthorized => statusCode == 401 || statusCode == 403;

  static String _networkMessage(DioExceptionType type) => switch (type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      'Serverul nu răspunde. Încearcă din nou.',
    DioExceptionType.connectionError => 'Nu se poate conecta la server.',
    _ => 'A apărut o eroare neașteptată.',
  };

  @override
  String toString() => 'ApiException($statusCode): $message';
}
