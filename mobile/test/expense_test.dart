import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/features/expenses/data/expense.dart';

Map<String, dynamic> expenseJson({
  List<Map<String, dynamic>> debts = const [],
}) => {
  'id': 'e-1',
  'date': '2026-12-23',
  'amount': '120.50',
  'store': 'Lidl',
  'note': '',
  'link': '',
  'person': 'u-1',
  'person_name': 'ana',
  'category': 'c-1',
  'category_name': 'Mâncare',
  'subcategory': 's-1',
  'subcategory_name': 'Supermarket',
  'debts': debts,
};

Map<String, dynamic> debtJson(String status, {String? debtor}) => {
  'id': 'd-$status',
  'debtor': debtor,
  'debtor_name': debtor == null ? 'Ion' : '',
  'debtor_label': debtor == null ? 'Ion' : 'maria',
  'amount': '40.00',
  'status': status,
  'settled_at': null,
};

void main() {
  test('fromJson citește câmpurile, suma rămâne text', () {
    final expense = Expense.fromJson(expenseJson());

    expect(expense.date, DateTime(2026, 12, 23));
    expect(expense.amount, '120.50');
    expect(expense.categoryName, 'Mâncare');
    expect(expense.hasOpenDebts, isFalse);
  });

  test('datoriile: doar cele deschise contează ca deschise', () {
    final closed = Expense.fromJson(
      expenseJson(debts: [debtJson('settled'), debtJson('canceled')]),
    );
    expect(closed.hasOpenDebts, isFalse);
    expect(closed.debts, hasLength(2));

    final open = Expense.fromJson(
      expenseJson(
        debts: [
          debtJson('settled'),
          debtJson('open', debtor: 'u-2'),
        ],
      ),
    );
    expect(open.hasOpenDebts, isTrue);
    expect(open.openDebts.single.debtor, 'u-2');
    expect(open.openDebts.single.debtorLabel, 'maria');
  });

  test('ExpenseList: total și număr', () {
    final list = ExpenseList.fromJson({
      'expenses': [expenseJson(), expenseJson()],
      'total': '241.00',
      'open_debts_count': 3,
    });

    expect(list.count, 2);
    expect(list.openDebtsCount, 3);
    expect(list.total, '241.00');
  });

  test('ExpenseInput.toJson: data ca text, fără datorii', () {
    final json = ExpenseInput(
      date: DateTime(2026, 1, 5),
      amount: '9.90',
      store: 'Mega',
      person: 'u-1',
      category: 'c-1',
      subcategory: 's-1',
    ).toJson();

    expect(json['date'], '2026-01-05');
    expect(json['amount'], '9.90');
    expect(json['note'], '');
    expect(json.containsKey('debts'), isFalse);
  });

  test('ExpenseInput.toJson cu datorii: id păstrat, membru sau nume', () {
    ExpenseInput input(List<DebtInput>? debts) => ExpenseInput(
      date: DateTime(2026, 1, 5),
      amount: '90.00',
      store: 'Mega',
      person: 'u-1',
      category: 'c-1',
      subcategory: 's-1',
      debts: debts,
    );

    final json = input(const [
      DebtInput(id: 'd-1', debtor: 'u-2', amount: '30.00'),
      DebtInput(debtorName: 'Ion', amount: '20.00'),
    ]).toJson();
    expect(json['debts'], [
      {'id': 'd-1', 'debtor': 'u-2', 'debtor_name': '', 'amount': '30.00'},
      {'debtor': null, 'debtor_name': 'Ion', 'amount': '20.00'},
    ]);

    // Bifa debifată → lista goală (șterge datoriile deschise).
    expect(input(const []).toJson()['debts'], isEmpty);
  });
}
