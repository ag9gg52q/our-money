import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
    this.data,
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
        return ApiException(detail, statusCode: statusCode, data: data);
      }

      // Doar listele de texte sunt erori „pe câmp”; erorile pe rânduri (ex. `debts`:
      // `[{}, {"amount": [...]}]`) rămân în [data] și se citesc separat.
      final fieldErrors = <String, List<String>>{};
      var hasNestedErrors = false;
      data.forEach((field, value) {
        if (value is! List || value.isEmpty) return;
        final texts = value.whereType<String>().toList();
        if (texts.isNotEmpty) {
          fieldErrors[field] = texts;
        } else {
          hasNestedErrors = true;
        }
      });
      if (fieldErrors.isNotEmpty || hasNestedErrors) {
        final general = fieldErrors.remove('non_field_errors');
        final message =
            general?.first ??
            (fieldErrors.isNotEmpty
                ? fieldErrors.values.first.first
                : 'Verifică datele introduse.');
        return ApiException(
          message,
          statusCode: statusCode,
          fieldErrors: fieldErrors,
          data: data,
        );
      }
    }

    return ApiException(
      'Cererea nu a putut fi procesată (cod $statusCode).',
      statusCode: statusCode,
      data: data,
    );
  }

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  /// Corpul brut al răspunsului de eroare (pentru erori cu altă formă, ex. pe rânduri).
  final Object? data;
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
