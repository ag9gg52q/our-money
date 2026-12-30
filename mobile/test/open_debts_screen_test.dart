import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:our_money/features/debts/application/debts_providers.dart';
import 'package:our_money/features/debts/data/open_debt.dart';
import 'package:our_money/features/debts/presentation/open_debts_screen.dart';
import 'package:our_money/features/debts/presentation/settle_debt_sheet.dart';

OpenDebt _debt({String? debtor = 'u-2', String label = 'maria'}) => OpenDebt(
  id: 'd-1',
  debtor: debtor,
  debtorLabel: label,
  amount: '50.00',
  expenseId: 'e-1',
  expenseDate: DateTime(2026, 12, 20),
  expenseStore: 'Lidl',
  expenseAmount: '200.00',
  payerName: 'ana',
);

Widget _app(List<OpenDebt> debts) => ProviderScope(
  overrides: [openDebtsProvider.overrideWith((ref) async => debts)],
  child: MaterialApp(
    locale: const Locale('ro'),
    supportedLocales: const [Locale('ro')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: const OpenDebtsScreen(),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('ro'));

  test('validarea sumei întoarse: nu peste datorie (în bani întregi)', () {
    expect(validateSettleAmount('50', '50.00'), isNull);
    expect(validateSettleAmount('20,5', '50.00'), isNull);
    expect(
      validateSettleAmount('50,01', '50.00'),
      'Suma întoarsă nu poate depăși datoria (50,00 lei).',
    );
    expect(validateSettleAmount('0', '50.00'), isNotNull);
    expect(validateSettleAmount('', '50.00'), isNotNull);
  });

  testWidgets('rândul datoriei, ca pe web', (tester) async {
    await tester.pumpWidget(_app([_debt()]));
    await tester.pumpAndSettle();

    expect(find.textContaining('îi datorează lui ana'), findsOneWidget);
    expect(find.text('20 dec. 2026 · Lidl · din 200,00 lei'), findsOneWidget);
    expect(find.text('50,00 lei'), findsOneWidget);
    expect(find.text('Întoarce'), findsOneWidget);
    expect(find.byTooltip('Anulează datoria'), findsOneWidget);
  });

  testWidgets('listă goală', (tester) async {
    await tester.pumpWidget(_app(const []));
    await tester.pumpAndSettle();

    expect(find.text('Nimeni nu datorează nimic.'), findsOneWidget);
  });

  testWidgets('foaia de întoarcere: suma implicită și validarea', (
    tester,
  ) async {
    await tester.pumpWidget(_app([_debt()]));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Întoarce'));
    await tester.pumpAndSettle();
    expect(find.text('Datorie întoarsă'), findsOneWidget);
    expect(find.text('50,00'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '60');
    await tester.tap(find.text('Confirmă'));
    await tester.pumpAndSettle();
    expect(
      find.text('Suma întoarsă nu poate depăși datoria (50,00 lei).'),
      findsOneWidget,
    );

    await tester.tap(find.text('Renunță'));
    await tester.pumpAndSettle();
    expect(find.text('Datorie întoarsă'), findsNothing);
  });

  testWidgets('anularea cere confirmare cu textul web-ului', (tester) async {
    await tester.pumpWidget(_app([_debt()]));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Anulează datoria'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'maria nu mai datorează 50,00 lei. '
        'Cheltuiala lui ana rămâne neschimbată.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Renunță'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
