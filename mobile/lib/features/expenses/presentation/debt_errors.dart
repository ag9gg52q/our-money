import '../../../core/api/api_exception.dart';

/// Erorile serverului pentru datoriile unei cheltuieli: fie pentru toată lista
/// (`{"debts": ["..."]}`), fie pe rânduri, după poziție (`{"debts": [{}, {"amount": ["..."]}]}`).
class DebtErrors {
  const DebtErrors({this.list, this.rows = const {}});

  /// Eroarea pentru toată lista (ex. totalul datoriilor depășește suma).
  final String? list;

  /// Erorile pe rânduri: poziția rândului → câmp (`debtor`, `debtor_name`, `amount`) → mesaj.
  final Map<int, Map<String, String>> rows;

  bool get isEmpty => list == null && rows.isEmpty;
}

/// Citește erorile de datorii din corpul brut al răspunsului (ca `getDebtErrors` de pe web).
DebtErrors parseDebtErrors(ApiException? error) {
  final data = error?.data;
  if (data is! Map<String, dynamic>) return const DebtErrors();
  final value = data['debts'];
  if (value is! List || value.isEmpty) return const DebtErrors();

  final texts = value.whereType<String>().toList();
  if (texts.isNotEmpty) return DebtErrors(list: texts.join(' '));

  final rows = <int, Map<String, String>>{};
  for (var index = 0; index < value.length; index++) {
    final item = value[index];
    if (item is! Map || item.isEmpty) continue;
    rows[index] = {
      for (final entry in item.entries)
        if (entry.value is List)
          entry.key as String: (entry.value as List).join(' '),
    };
  }
  return DebtErrors(rows: rows);
}
