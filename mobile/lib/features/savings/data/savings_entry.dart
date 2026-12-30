import '../../../core/format/months.dart';

/// Tipul unei operațiuni: depunerea crește soldul, retragerea îl scade.
enum SavingsKind { deposit, withdrawal }

/// O operațiune din economii. Suma are semn (text din API): `"500.00"` = depunere,
/// `"-200.00"` = retragere.
class SavingsEntry {
  const SavingsEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.note,
    required this.person,
    required this.personName,
  });

  factory SavingsEntry.fromJson(Map<String, dynamic> json) => SavingsEntry(
    id: json['id'] as String,
    date: parseApiDate(json['date'] as String),
    amount: json['amount'] as String,
    note: (json['note'] as String?) ?? '',
    person: json['person'] as String,
    personName: json['person_name'] as String,
  );

  final String id;
  final DateTime date;
  final String amount;
  final String note;
  final String person;
  final String personName;

  bool get isWithdrawal => amount.trim().startsWith('-');

  SavingsKind get kind =>
      isWithdrawal ? SavingsKind.withdrawal : SavingsKind.deposit;

  /// Suma fără semn, pentru afișare și editare.
  String get absoluteAmount => absoluteApiAmount(amount);

  @override
  String toString() => 'SavingsEntry($id, ${formatApiDate(date)}, $kind)';
}

/// Răspunsul `GET savings/`: toate operațiunile (cele mai noi primele) și sumarul lor.
class SavingsOverview {
  const SavingsOverview({
    required this.entries,
    required this.balance,
    required this.deposits,
    required this.withdrawals,
  });

  factory SavingsOverview.fromJson(Map<String, dynamic> json) =>
      SavingsOverview(
        entries: (json['savings_entries'] as List<dynamic>)
            .map((item) => SavingsEntry.fromJson(item as Map<String, dynamic>))
            .toList(),
        balance: json['balance'] as String,
        deposits: json['deposits'] as String,
        withdrawals: json['withdrawals'] as String,
      );

  final List<SavingsEntry> entries;
  final String balance;
  final String deposits;

  /// Totalul retragerilor, negativ (ex. `"-300.00"`).
  final String withdrawals;
}

/// `"-200.00"` → `"200.00"`; o sumă pozitivă rămâne la fel.
String absoluteApiAmount(String amount) {
  final trimmed = amount.trim();
  return trimmed.startsWith('-') ? trimmed.substring(1) : trimmed;
}

/// Suma pentru API după tip: retragerea primește „-” în față (fără `double`).
String signedAmount(SavingsKind kind, String apiAmount) {
  final absolute = absoluteApiAmount(apiAmount);
  return kind == SavingsKind.withdrawal ? '-$absolute' : absolute;
}

/// Câmpurile trimise la `POST savings/` și `PATCH savings/<id>/`.
class SavingsEntryInput {
  const SavingsEntryInput({
    required this.date,
    required this.kind,
    required this.amount,
    required this.person,
    this.note = '',
  });

  final DateTime date;
  final SavingsKind kind;

  /// Suma validată, fără semn, în formatul API-ului (`"200.00"`).
  final String amount;
  final String person;
  final String note;

  Map<String, dynamic> toJson() => {
    'date': formatApiDate(date),
    'amount': signedAmount(kind, amount),
    'person': person,
    'note': note,
  };
}
