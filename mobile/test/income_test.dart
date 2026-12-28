import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/features/incomes/data/income.dart';

Map<String, dynamic> incomeJson() => {
  'id': 'i-1',
  'date': '2026-12-15',
  'amount': '5400.00',
  'note': 'Decembrie',
  'person': 'u-1',
  'person_name': 'ana',
  'income_source': 's-1',
  'income_source_name': 'Salariu',
};

void main() {
  test('fromJson citește câmpurile, suma rămâne text', () {
    final income = Income.fromJson(incomeJson());

    expect(income.date, DateTime(2026, 12, 15));
    expect(income.amount, '5400.00');
    expect(income.incomeSourceName, 'Salariu');
    expect(income.note, 'Decembrie');
  });

  test('IncomeList: total și număr', () {
    final list = IncomeList.fromJson({
      'incomes': [incomeJson(), incomeJson(), incomeJson()],
      'total': '16200.00',
    });

    expect(list.count, 3);
    expect(list.total, '16200.00');
  });

  test('IncomeInput.toJson: data ca text, sursa ca income_source', () {
    final json = IncomeInput(
      date: DateTime(2026, 2, 3),
      amount: '100.50',
      person: 'u-1',
      incomeSource: 's-1',
    ).toJson();

    expect(json, {
      'date': '2026-02-03',
      'amount': '100.50',
      'person': 'u-1',
      'income_source': 's-1',
      'note': '',
    });
  });
}
