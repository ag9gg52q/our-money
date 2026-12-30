import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/features/debts/data/open_debt.dart';

void main() {
  test('fromJson: datornic membru și din afară', () {
    Map<String, dynamic> json({String? debtor}) => {
      'id': 'd-1',
      'debtor': debtor,
      'debtor_name': debtor == null ? 'Ion' : '',
      'debtor_label': debtor == null ? 'Ion' : 'maria',
      'amount': '50.00',
      'status': 'open',
      'settled_at': null,
      'expense': 'e-1',
      'expense_date': '2026-12-20',
      'expense_store': 'Lidl',
      'expense_amount': '200.00',
      'payer_name': 'ana',
    };

    final member = OpenDebt.fromJson(json(debtor: 'u-2'));
    expect(member.debtorIsMember, isTrue);
    expect(member.debtorLabel, 'maria');
    expect(member.expenseDate, DateTime(2026, 12, 20));
    expect(member.payerName, 'ana');

    final outsider = OpenDebt.fromJson(json());
    expect(outsider.debtorIsMember, isFalse);
    expect(outsider.debtorLabel, 'Ion');
  });
}
