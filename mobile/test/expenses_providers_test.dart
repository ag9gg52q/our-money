import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/api/api_exception.dart';
import 'package:our_money/core/format/months.dart';
import 'package:our_money/core/state/selected_month.dart';
import 'package:our_money/features/expenses/application/expenses_providers.dart';
import 'package:our_money/features/expenses/data/expense.dart';
import 'package:our_money/features/expenses/data/expenses_api.dart';

Expense _expense(DateTime date) => Expense(
  id: 'e-1',
  date: date,
  amount: '10.00',
  store: 'Lidl',
  note: '',
  link: '',
  person: 'u-1',
  personName: 'ana',
  category: 'c-1',
  categoryName: 'Mâncare',
  subcategory: 's-1',
  subcategoryName: 'Supermarket',
  hasOpenDebts: false,
);

/// API fals: ține minte lunile cerute și întoarce cheltuiala salvată.
class FakeExpensesApi implements ExpensesApi {
  final requestedMonths = <YearMonth>[];
  ApiException? saveError;

  @override
  Future<ExpenseList> fetchMonth(YearMonth month) async {
    requestedMonths.add(month);
    return ExpenseList(expenses: [_expense(month.firstDay)], total: '10.00');
  }

  @override
  Future<Expense> create(ExpenseInput input) async {
    if (saveError != null) throw saveError!;
    return _expense(input.date);
  }

  @override
  Future<Expense> update(String id, ExpenseInput input) => create(input);

  @override
  Future<void> delete(String id) async {}
}

ExpenseInput _input(DateTime date) => ExpenseInput(
  date: date,
  amount: '10.00',
  store: 'Lidl',
  person: 'u-1',
  category: 'c-1',
  subcategory: 's-1',
);

void main() {
  late FakeExpensesApi api;
  late ProviderContainer container;

  setUp(() {
    api = FakeExpensesApi();
    container = ProviderContainer(
      overrides: [expensesApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
  });

  test('luna aleasă pornește de la luna curentă și se mută', () {
    final notifier = container.read(selectedMonthProvider.notifier);
    final current = YearMonth.current();

    expect(container.read(selectedMonthProvider), current);
    notifier.previous();
    expect(container.read(selectedMonthProvider), current.shift(-1));
    notifier.next();
    notifier.next();
    expect(container.read(selectedMonthProvider), current.shift(1));
  });

  test('lista unei luni vine din API', () async {
    const month = YearMonth(2026, 12);
    final list = await container.read(monthExpensesProvider(month).future);

    expect(list.count, 1);
    expect(api.requestedMonths, [month]);
  });

  test('salvarea selectează luna cheltuielii și reîncarcă lista', () async {
    const month = YearMonth(2026, 3);
    final subscription = container.listen(
      monthExpensesProvider(month),
      (_, _) {},
    );
    await container.read(monthExpensesProvider(month).future);

    await container
        .read(expenseActionsProvider)
        .save(_input(DateTime(2026, 3, 10)));

    expect(container.read(selectedMonthProvider), month);
    await container.read(monthExpensesProvider(month).future);
    expect(api.requestedMonths, [month, month]);
    subscription.close();
  });

  test('o eroare la salvare ajunge la ecran și nu schimbă luna', () async {
    api.saveError = const ApiException('Eroare', statusCode: 400);
    final before = container.read(selectedMonthProvider);

    await expectLater(
      container.read(expenseActionsProvider).save(_input(DateTime(2020, 1, 1))),
      throwsA(isA<ApiException>()),
    );
    expect(container.read(selectedMonthProvider), before);
  });
}
