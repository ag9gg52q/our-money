import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/format/money.dart';

void main() {
  group('formatAmount', () {
    test('mii cu punct, zecimale cu virgulă, sufix lei', () {
      expect(formatAmount('1234.50'), '1.234,50 lei');
      expect(formatAmount('1234567.05'), '1.234.567,05 lei');
      expect(formatAmount('999.99'), '999,99 lei');
      expect(formatAmount('0.10'), '0,10 lei');
    });

    test('completează zecimalele și păstrează semnul', () {
      expect(formatAmount('12'), '12,00 lei');
      expect(formatAmount('12.5'), '12,50 lei');
      expect(formatAmount('-1500.00'), '-1.500,00 lei');
    });
  });

  group('parseAmountInput', () {
    test('sume valide → formatul API-ului', () {
      expect(parseAmountInput('12'), '12.00');
      expect(parseAmountInput('12,5'), '12.50');
      expect(parseAmountInput('12.55'), '12.55');
      expect(parseAmountInput(' 0,01 '), '0.01');
      expect(parseAmountInput('007'), '7.00');
    });

    test('sume invalide → null', () {
      for (final input in ['', '0', '0,00', 'abc', '1,234', '-5', '1.000,50']) {
        expect(parseAmountInput(input), isNull, reason: input);
      }
    });
  });

  test('toInputAmount pune virgulă', () {
    expect(toInputAmount('12.50'), '12,50');
  });

  test('formatExpenseCount: regula lui „de”', () {
    expect(formatExpenseCount(0), '0 cheltuieli');
    expect(formatExpenseCount(1), '1 cheltuială');
    expect(formatExpenseCount(5), '5 cheltuieli');
    expect(formatExpenseCount(19), '19 cheltuieli');
    expect(formatExpenseCount(20), '20 de cheltuieli');
    expect(formatExpenseCount(101), '101 cheltuieli');
    expect(formatExpenseCount(120), '120 de cheltuieli');
  });

  test('formatIncomeCount: aceeași regulă', () {
    expect(formatIncomeCount(1), '1 venit');
    expect(formatIncomeCount(3), '3 venituri');
    expect(formatIncomeCount(20), '20 de venituri');
    expect(formatIncomeCount(105), '105 venituri');
  });

  test('amountToCents: bani întregi, fără double', () {
    expect(amountToCents('12.50'), 1250);
    expect(amountToCents('12.5'), 1250);
    expect(amountToCents('7'), 700);
    expect(amountToCents('0.01'), 1);
    expect(amountToCents('-3.00'), -300);
    expect(() => amountToCents('abc'), throwsFormatException);
  });
}
