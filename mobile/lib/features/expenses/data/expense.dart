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
    required this.hasOpenDebts,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    final debts = (json['debts'] as List<dynamic>?) ?? const [];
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
      hasOpenDebts: debts.any(
        (debt) => (debt as Map<String, dynamic>)['status'] == 'open',
      ),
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

  /// Are datorii deschise; ele se gestionează deocamdată doar pe site.
  final bool hasOpenDebts;

  @override
  String toString() => 'Expense($id, ${formatApiDate(date)})';
}

/// Răspunsul listei: cheltuielile lunii (cele mai noi primele) și totalul lor.
class ExpenseList {
  const ExpenseList({required this.expenses, required this.total});

  factory ExpenseList.fromJson(Map<String, dynamic> json) => ExpenseList(
    expenses: (json['expenses'] as List<dynamic>)
        .map((item) => Expense.fromJson(item as Map<String, dynamic>))
        .toList(),
    total: json['total'] as String,
  );

  final List<Expense> expenses;
  final String total;

  int get count => expenses.length;
}

/// Câmpurile editabile, trimise la `POST expenses/` și `PATCH expenses/<id>/`.
/// Nu conține `debts`: un PATCH fără ele lasă datoriile neatinse.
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

  Map<String, dynamic> toJson() => {
    'date': formatApiDate(date),
    'amount': amount,
    'store': store,
    'person': person,
    'category': category,
    'subcategory': subcategory,
    'note': note,
    'link': link,
  };
}
