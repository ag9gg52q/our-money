import '../../../core/format/months.dart';

/// Un venit, așa cum vine din `GET incomes/`. Suma rămâne text (`"123.45"`), fără `double`.
class Income {
  const Income({
    required this.id,
    required this.date,
    required this.amount,
    required this.note,
    required this.person,
    required this.personName,
    required this.incomeSource,
    required this.incomeSourceName,
  });

  factory Income.fromJson(Map<String, dynamic> json) => Income(
    id: json['id'] as String,
    date: parseApiDate(json['date'] as String),
    amount: json['amount'] as String,
    note: (json['note'] as String?) ?? '',
    person: json['person'] as String,
    personName: json['person_name'] as String,
    incomeSource: json['income_source'] as String,
    incomeSourceName: json['income_source_name'] as String,
  );

  final String id;
  final DateTime date;
  final String amount;
  final String note;
  final String person;
  final String personName;
  final String incomeSource;
  final String incomeSourceName;

  @override
  String toString() => 'Income($id, ${formatApiDate(date)})';
}

/// Răspunsul listei: veniturile lunii (cele mai noi primele) și totalul lor.
class IncomeList {
  const IncomeList({required this.incomes, required this.total});

  factory IncomeList.fromJson(Map<String, dynamic> json) => IncomeList(
    incomes: (json['incomes'] as List<dynamic>)
        .map((item) => Income.fromJson(item as Map<String, dynamic>))
        .toList(),
    total: json['total'] as String,
  );

  final List<Income> incomes;
  final String total;

  int get count => incomes.length;
}

/// Câmpurile editabile, trimise la `POST incomes/` și `PATCH incomes/<id>/`.
class IncomeInput {
  const IncomeInput({
    required this.date,
    required this.amount,
    required this.person,
    required this.incomeSource,
    this.note = '',
  });

  final DateTime date;

  /// Suma deja validată, în formatul API-ului (`"12.50"`).
  final String amount;
  final String person;
  final String incomeSource;
  final String note;

  Map<String, dynamic> toJson() => {
    'date': formatApiDate(date),
    'amount': amount,
    'person': person,
    'income_source': incomeSource,
    'note': note,
  };
}
