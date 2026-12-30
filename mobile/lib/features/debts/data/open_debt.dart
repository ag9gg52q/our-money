import '../../../core/format/months.dart';

/// O datorie deschisă din `GET expenses/debts/`, cu detaliile cheltuielii ei.
class OpenDebt {
  const OpenDebt({
    required this.id,
    required this.debtor,
    required this.debtorLabel,
    required this.amount,
    required this.expenseId,
    required this.expenseDate,
    required this.expenseStore,
    required this.expenseAmount,
    required this.payerName,
  });

  factory OpenDebt.fromJson(Map<String, dynamic> json) => OpenDebt(
    id: json['id'] as String,
    debtor: json['debtor'] as String?,
    debtorLabel: json['debtor_label'] as String,
    amount: json['amount'] as String,
    expenseId: json['expense'] as String,
    expenseDate: parseApiDate(json['expense_date'] as String),
    expenseStore: (json['expense_store'] as String?) ?? '',
    expenseAmount: json['expense_amount'] as String,
    payerName: json['payer_name'] as String,
  );

  final String id;

  /// Membrul care datorează, sau `null` pentru o persoană din afara gospodăriei.
  final String? debtor;
  final String debtorLabel;
  final String amount;
  final String expenseId;
  final DateTime expenseDate;
  final String expenseStore;
  final String expenseAmount;

  /// Cine a plătit cheltuiala (și primește banii înapoi).
  final String payerName;

  bool get debtorIsMember => debtor != null;
}
