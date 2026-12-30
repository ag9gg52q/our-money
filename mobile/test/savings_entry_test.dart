import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/features/savings/data/savings_entry.dart';

Map<String, dynamic> entryJson(String amount) => {
  'id': 's-1',
  'date': '2026-12-10',
  'amount': amount,
  'note': 'Pentru vacanță',
  'person': 'u-1',
  'person_name': 'ana',
};

void main() {
  test('depunere și retragere din semnul sumei', () {
    final deposit = SavingsEntry.fromJson(entryJson('500.00'));
    expect(deposit.isWithdrawal, isFalse);
    expect(deposit.kind, SavingsKind.deposit);
    expect(deposit.absoluteAmount, '500.00');

    final withdrawal = SavingsEntry.fromJson(entryJson('-200.00'));
    expect(withdrawal.isWithdrawal, isTrue);
    expect(withdrawal.kind, SavingsKind.withdrawal);
    expect(withdrawal.absoluteAmount, '200.00');
    expect(withdrawal.date, DateTime(2026, 12, 10));
  });

  test('SavingsOverview: operațiuni și sumar', () {
    final overview = SavingsOverview.fromJson({
      'savings_entries': [entryJson('500.00'), entryJson('-200.00')],
      'balance': '300.00',
      'deposits': '500.00',
      'withdrawals': '-200.00',
    });

    expect(overview.entries, hasLength(2));
    expect(overview.balance, '300.00');
    expect(overview.withdrawals, '-200.00');
  });

  test('semnul vine din tip, nu din ce scrie utilizatorul', () {
    expect(signedAmount(SavingsKind.deposit, '50.00'), '50.00');
    expect(signedAmount(SavingsKind.withdrawal, '50.00'), '-50.00');
    expect(signedAmount(SavingsKind.withdrawal, '-50.00'), '-50.00');
    expect(signedAmount(SavingsKind.deposit, '-50.00'), '50.00');
  });

  test('SavingsEntryInput.toJson', () {
    final json = SavingsEntryInput(
      date: DateTime(2026, 3, 4),
      kind: SavingsKind.withdrawal,
      amount: '120.00',
      person: 'u-1',
    ).toJson();

    expect(json, {
      'date': '2026-03-04',
      'amount': '-120.00',
      'person': 'u-1',
      'note': '',
    });
  });
}
