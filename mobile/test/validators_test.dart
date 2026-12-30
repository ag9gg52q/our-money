import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/api/api_exception.dart';
import 'package:our_money/core/forms/validators.dart';
import 'package:our_money/features/expenses/presentation/expense_form_logic.dart';

void main() {
  group('validatori', () {
    test('text și alegere obligatorii', () {
      expect(validateRequiredText(''), emptyFieldMessage);
      expect(validateRequiredText('   '), emptyFieldMessage);
      expect(validateRequiredText('Lidl'), isNull);
      expect(validateRequiredChoice(null), emptyFieldMessage);
      expect(validateRequiredChoice('c-1'), isNull);
    });

    test('suma', () {
      expect(validateAmount(''), emptyFieldMessage);
      expect(validateAmount('0'), invalidAmountMessage);
      expect(validateAmount('12,555'), invalidAmountMessage);
      expect(validateAmount('12,50'), isNull);
    });

    test('linkul e opțional, dar doar http(s)', () {
      expect(validateLink(''), isNull);
      expect(validateLink('https://bon.ro/1'), isNull);
      expect(validateLink('HTTP://bon.ro'), isNull);
      expect(validateLink('bon.ro'), invalidLinkMessage);
    });
  });

  group('erorile serverului', () {
    test('eroare generală → bandă', () {
      const error = ApiException('Nu se poate conecta la server.');
      expect(
        bannerMessage(error, expenseFormFields),
        'Nu se poate conecta la server.',
      );
    });

    test('eroare pe un câmp de pe ecran → sub câmp, fără bandă', () {
      const error = ApiException(
        'Acest câmp nu poate fi gol.',
        statusCode: 400,
        fieldErrors: {
          'store': ['Acest câmp nu poate fi gol.'],
        },
      );
      expect(bannerMessage(error, expenseFormFields), isNull);
      expect(serverFieldError(error, 'store'), 'Acest câmp nu poate fi gol.');
      expect(serverFieldError(error, 'amount'), isNull);
    });

    test('eroare pe un câmp care nu e pe ecran → bandă', () {
      const error = ApiException(
        'Gospodăria nu e validă.',
        statusCode: 400,
        fieldErrors: {
          'household': ['Gospodăria nu e validă.'],
        },
      );
      expect(
        bannerMessage(error, expenseFormFields),
        'Gospodăria nu e validă.',
      );
    });

    test('eroare pe lista de datorii → sub secțiune, nu în bandă', () {
      const error = ApiException(
        'Datoriile depășesc suma.',
        statusCode: 400,
        fieldErrors: {
          'debts': ['Datoriile depășesc suma.'],
        },
      );
      expect(bannerMessage(error, expenseFormFields), isNull);
    });

    test('fără eroare → nimic', () {
      expect(bannerMessage(null, expenseFormFields), isNull);
      expect(serverFieldError(null, 'store'), isNull);
    });
  });
}
