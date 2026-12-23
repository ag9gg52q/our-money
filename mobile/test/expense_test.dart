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

void main() {
  test('fromJson citește câmpurile, suma rămâne text', () {
    final expense = Expense.fromJson(expenseJson());

    expect(expense.date, DateTime(2026, 12, 23));
    expect(expense.amount, '120.50');
    expect(expense.categoryName, 'Mâncare');
    expect(expense.hasOpenDebts, isFalse);
  });

  test('hasOpenDebts doar pentru datorii deschise', () {
    expect(
      Expense.fromJson(
        expenseJson(
          debts: [
            {'status': 'settled'},
            {'status': 'cancelled'},
          ],
        ),
      ).hasOpenDebts,
      isFalse,
    );
    expect(
      Expense.fromJson(
        expenseJson(
          debts: [
            {'status': 'settled'},
            {'status': 'open'},
          ],
        ),
      ).hasOpenDebts,
      isTrue,
    );
  });

  test('ExpenseList: total și număr', () {
    final list = ExpenseList.fromJson({
      'expenses': [expenseJson(), expenseJson()],
      'total': '241.00',
      'open_debts_count': 0,
    });

    expect(list.count, 2);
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
}
