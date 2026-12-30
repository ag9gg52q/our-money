import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/api/api_exception.dart';
import 'package:our_money/core/format/months.dart';
import 'package:our_money/core/state/selected_month.dart';
import 'package:our_money/features/debts/application/debts_providers.dart';
import 'package:our_money/features/debts/data/debts_api.dart';
import 'package:our_money/features/debts/data/open_debt.dart';
import 'package:our_money/features/expenses/application/expenses_providers.dart';
import 'package:our_money/features/expenses/data/expense.dart';
import 'package:our_money/features/expenses/data/expenses_api.dart';
import 'package:our_money/features/incomes/application/incomes_providers.dart';
import 'package:our_money/features/incomes/data/income.dart';
import 'package:our_money/features/incomes/data/incomes_api.dart';

final _debt = OpenDebt(
  id: 'd-1',
  debtor: 'u-2',
  debtorLabel: 'maria',
  amount: '50.00',
  expenseId: 'e-1',
  expenseDate: DateTime(2026, 12, 20),
  expenseStore: 'Lidl',
  expenseAmount: '200.00',
  payerName: 'ana',
);

class FakeDebtsApi implements DebtsApi {
  var fetches = 0;
  final settled = <(String, String, DateTime)>[];
  final canceled = <String>[];
  ApiException? error;

  @override
  Future<List<OpenDebt>> fetchOpen() async {
    fetches++;
    return [_debt];
  }

  @override
  Future<void> settle(
    String id, {
    required String amount,
    required DateTime date,
  }) async {
    if (error != null) throw error!;
    settled.add((id, amount, date));
  }

  @override
  Future<void> cancel(String id) async {
    if (error != null) throw error!;
    canceled.add(id);
  }
}

/// Numără de câte ori se cere lista lunii (ca să vedem reîncărcarea după acțiuni).
class CountingExpensesApi implements ExpensesApi {
  var fetches = 0;

  @override
  Future<ExpenseList> fetchMonth(YearMonth month) async {
    fetches++;
    return const ExpenseList(expenses: [], total: '0.00');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class CountingIncomesApi implements IncomesApi {
  var fetches = 0;

  @override
  Future<IncomeList> fetchMonth(YearMonth month) async {
    fetches++;
    return const IncomeList(incomes: [], total: '0.00');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeDebtsApi debts;
  late CountingExpensesApi expenses;
  late CountingIncomesApi incomes;
  late ProviderContainer container;
  const month = YearMonth(2026, 12);

  setUp(() async {
    debts = FakeDebtsApi();
    expenses = CountingExpensesApi();
    incomes = CountingIncomesApi();
    container = ProviderContainer(
      overrides: [
        debtsApiProvider.overrideWithValue(debts),
        expensesApiProvider.overrideWithValue(expenses),
        incomesApiProvider.overrideWithValue(incomes),
      ],
    );
    addTearDown(container.dispose);
    // Ecranele „ascultă” listele; în test le ascultăm noi.
    container
      ..listen(openDebtsProvider, (_, _) {})
      ..listen(monthExpensesProvider(month), (_, _) {})
      ..listen(monthIncomesProvider(month), (_, _) {});
    await container.read(openDebtsProvider.future);
    await container.read(monthExpensesProvider(month).future);
    await container.read(monthIncomesProvider(month).future);
  });

  Future<void> reloadAll() async {
    await container.read(openDebtsProvider.future);
    await container.read(monthExpensesProvider(month).future);
    await container.read(monthIncomesProvider(month).future);
  }

  test('întoarcerea reîncarcă datoriile, cheltuielile și veniturile', () async {
    final monthBefore = container.read(selectedMonthProvider);

    await container
        .read(debtActionsProvider)
        .settle(_debt, amount: '50.00', date: DateTime(2026, 12, 28));
    await reloadAll();

    expect(debts.settled.single, ('d-1', '50.00', DateTime(2026, 12, 28)));
    expect(debts.fetches, 2);
    expect(expenses.fetches, 2);
    expect(incomes.fetches, 2);
    // Luna comună nu se schimbă.
    expect(container.read(selectedMonthProvider), monthBefore);
  });

  test('anularea reîncarcă listele', () async {
    await container.read(debtActionsProvider).cancel(_debt);
    await reloadAll();

    expect(debts.canceled, ['d-1']);
    expect(debts.fetches, 2);
  });

  test('o eroare ajunge la ecran, fără reîncărcare', () async {
    debts.error = const ApiException('Datoria nu mai e deschisă.');

    await expectLater(
      container.read(debtActionsProvider).cancel(_debt),
      throwsA(isA<ApiException>()),
    );
    expect(debts.fetches, 1);
  });
}
