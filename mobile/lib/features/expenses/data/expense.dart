import '../../../core/format/months.dart';

/// O cheltuială, așa cum vine din `GET expenses/`. Suma rămâne text (`"123.45"`), fără `double`.
class Expense {
  const Expense({
    required this.id,
    required this.date,
    required this.amount,
    required this.store,
    required this.note,
    required this.link,
    required this.person,
    required this.personName,
    required this.category,
    required this.categoryName,
    required this.subcategory,
    required this.subcategoryName,
    this.debts = const [],
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      date: parseApiDate(json['date'] as String),
      amount: json['amount'] as String,
      store: json['store'] as String,
      note: (json['note'] as String?) ?? '',
      link: (json['link'] as String?) ?? '',
      person: json['person'] as String,
      personName: json['person_name'] as String,
      category: json['category'] as String,
      categoryName: json['category_name'] as String,
      subcategory: json['subcategory'] as String,
      subcategoryName: json['subcategory_name'] as String,
      debts: ((json['debts'] as List<dynamic>?) ?? const [])
          .map((item) => ExpenseDebt.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final DateTime date;
  final String amount;
  final String store;
  final String note;
  final String link;
  final String person;
  final String personName;
  final String category;
  final String categoryName;
  final String subcategory;
  final String subcategoryName;

  /// Toate datoriile cheltuielii (deschise, întoarse, anulate).
  final List<ExpenseDebt> debts;

  List<ExpenseDebt> get openDebts => debts.where((d) => d.isOpen).toList();

  bool get hasOpenDebts => debts.any((d) => d.isOpen);

  @override
  String toString() => 'Expense($id, ${formatApiDate(date)})';
}

/// O datorie a unei cheltuieli: cine datorează (membru sau nume din afară) și cât.
class ExpenseDebt {
  const ExpenseDebt({
    required this.id,
    required this.debtor,
    required this.debtorName,
    required this.debtorLabel,
    required this.amount,
    required this.status,
  });

  factory ExpenseDebt.fromJson(Map<String, dynamic> json) => ExpenseDebt(
    id: json['id'] as String,
    debtor: json['debtor'] as String?,
    debtorName: (json['debtor_name'] as String?) ?? '',
    debtorLabel: (json['debtor_label'] as String?) ?? '',
    amount: json['amount'] as String,
    status: json['status'] as String,
  );

  final String id;

  /// Membrul gospodăriei care datorează, sau `null` pentru o persoană din afară.
  final String? debtor;

  /// Numele persoanei din afară (gol pentru un membru).
  final String debtorName;

  /// Ce se afișează: username-ul membrului sau numele din afară.
  final String debtorLabel;
  final String amount;

  /// `open`, `settled` (întoarsă) sau `canceled` (anulată).
  final String status;

  bool get isOpen => status == 'open';
}

/// Răspunsul listei: cheltuielile lunii (cele mai noi primele), totalul lor și numărul
/// datoriilor deschise din toată gospodăria (pentru butonul „Datorii deschise”).
class ExpenseList {
  const ExpenseList({
    required this.expenses,
    required this.total,
    this.openDebtsCount = 0,
  });

  factory ExpenseList.fromJson(Map<String, dynamic> json) => ExpenseList(
    expenses: (json['expenses'] as List<dynamic>)
        .map((item) => Expense.fromJson(item as Map<String, dynamic>))
        .toList(),
    total: json['total'] as String,
    openDebtsCount: (json['open_debts_count'] as int?) ?? 0,
  );

  final List<Expense> expenses;
  final String total;
  final int openDebtsCount;

  int get count => expenses.length;
}

/// O datorie trimisă la salvarea cheltuielii. Cu [id]: datoria deschisă existentă se
/// actualizează; fără: se creează. Fie [debtor] (membru), fie [debtorName] (din afară).
class DebtInput {
  const DebtInput({
    this.id,
    this.debtor,
    this.debtorName = '',
    required this.amount,
  });

  final String? id;
  final String? debtor;
  final String debtorName;

  /// Suma deja validată, în formatul API-ului.
  final String amount;

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'debtor': debtor,
    'debtor_name': debtorName,
    'amount': amount,
  };
}

/// Câmpurile editabile, trimise la `POST expenses/` și `PATCH expenses/<id>/`.
/// [debts] e lista **completă** a datoriilor deschise dorite (`[]` le șterge pe toate cele
/// deschise); `null` = nu se trimite, deci datoriile rămân neatinse.
class ExpenseInput {
  const ExpenseInput({
    required this.date,
    required this.amount,
    required this.store,
    required this.person,
    required this.category,
    required this.subcategory,
    this.note = '',
    this.link = '',
    this.debts,
  });

  final DateTime date;

  /// Suma deja validată, în formatul API-ului (`"12.50"`).
  final String amount;
  final String store;
  final String person;
  final String category;
  final String subcategory;
  final String note;
  final String link;
  final List<DebtInput>? debts;

  Map<String, dynamic> toJson() => {
    'date': formatApiDate(date),
    'amount': amount,
    'store': store,
    'person': person,
    'category': category,
    'subcategory': subcategory,
    'note': note,
    'link': link,
    if (debts != null) 'debts': [for (final debt in debts!) debt.toJson()],
  };
}
