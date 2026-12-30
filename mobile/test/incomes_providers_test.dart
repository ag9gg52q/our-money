import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/api/api_exception.dart';
import 'package:our_money/core/format/months.dart';
import 'package:our_money/core/state/selected_month.dart';
import 'package:our_money/features/incomes/application/incomes_providers.dart';
import 'package:our_money/features/incomes/data/income.dart';
import 'package:our_money/features/incomes/data/incomes_api.dart';

Income _income(DateTime date) => Income(
  id: 'i-1',
  date: date,
  amount: '100.00',
  note: '',
  person: 'u-1',
  personName: 'ana',
  incomeSource: 's-1',
  incomeSourceName: 'Salariu',
);

class FakeIncomesApi implements IncomesApi {
  final requestedMonths = <YearMonth>[];
  ApiException? saveError;
  final deleted = <String>[];

  @override
  Future<IncomeList> fetchMonth(YearMonth month) async {
    requestedMonths.add(month);
    return IncomeList(incomes: [_income(month.firstDay)], total: '100.00');
  }

  @override
  Future<Income> create(IncomeInput input) async {
    if (saveError != null) throw saveError!;
    return _income(input.date);
  }

  @override
  Future<Income> update(String id, IncomeInput input) => create(input);

  @override
  Future<void> delete(String id) async => deleted.add(id);
}

IncomeInput _input(DateTime date) => IncomeInput(
  date: date,
  amount: '100.00',
  person: 'u-1',
  incomeSource: 's-1',
);

void main() {
  late FakeIncomesApi api;
  late ProviderContainer container;

  setUp(() {
    api = FakeIncomesApi();
    container = ProviderContainer(
      overrides: [incomesApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
  });

  test('lista unei luni vine din API', () async {
    const month = YearMonth(2026, 12);
    final list = await container.read(monthIncomesProvider(month).future);

    expect(list.count, 1);
    expect(api.requestedMonths, [month]);
  });

  test('salvarea mută luna comună (vizibilă și în Cheltuieli)', () async {
    const month = YearMonth(2025, 7);
    final subscription = container.listen(
      monthIncomesProvider(month),
      (_, _) {},
    );
    await container.read(monthIncomesProvider(month).future);

    await container
        .read(incomeActionsProvider)
        .save(_input(DateTime(2025, 7, 1)));

    // Același provider citit de ambele tab-uri.
    expect(container.read(selectedMonthProvider), month);
    await container.read(monthIncomesProvider(month).future);
    expect(api.requestedMonths, [month, month]);
    subscription.close();
  });

  test('ștergerea cheamă API-ul și selectează luna venitului', () async {
    await container
        .read(incomeActionsProvider)
        .delete(_income(DateTime(2024, 3, 9)));

    expect(api.deleted, ['i-1']);
    expect(container.read(selectedMonthProvider), const YearMonth(2024, 3));
  });

  test('o eroare la salvare ajunge la ecran și nu schimbă luna', () async {
    api.saveError = const ApiException('Eroare', statusCode: 400);
    final before = container.read(selectedMonthProvider);

    await expectLater(
      container.read(incomeActionsProvider).save(_input(DateTime(2020, 1, 1))),
      throwsA(isA<ApiException>()),
    );
    expect(container.read(selectedMonthProvider), before);
  });
}
