import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/api/api_exception.dart';
import 'package:our_money/core/state/selected_month.dart';
import 'package:our_money/features/savings/application/savings_providers.dart';
import 'package:our_money/features/savings/data/savings_api.dart';
import 'package:our_money/features/savings/data/savings_entry.dart';

final _entry = SavingsEntry(
  id: 's-1',
  date: DateTime(2026, 12, 10),
  amount: '-100.00',
  note: '',
  person: 'u-1',
  personName: 'ana',
);

class FakeSavingsApi implements SavingsApi {
  var fetches = 0;
  final sent = <Map<String, dynamic>>[];
  final deleted = <String>[];
  ApiException? error;

  @override
  Future<SavingsOverview> fetch() async {
    fetches++;
    return SavingsOverview(
      entries: [_entry],
      balance: '400.00',
      deposits: '500.00',
      withdrawals: '-100.00',
    );
  }

  @override
  Future<SavingsEntry> create(SavingsEntryInput input) async {
    if (error != null) throw error!;
    sent.add(input.toJson());
    return _entry;
  }

  @override
  Future<SavingsEntry> update(String id, SavingsEntryInput input) =>
      create(input);

  @override
  Future<void> delete(String id) async {
    if (error != null) throw error!;
    deleted.add(id);
  }
}

void main() {
  late FakeSavingsApi api;
  late ProviderContainer container;

  setUp(() async {
    api = FakeSavingsApi();
    container = ProviderContainer(
      overrides: [savingsApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
    container.listen(savingsProvider, (_, _) {});
    await container.read(savingsProvider.future);
  });

  test('salvarea trimite suma cu semn și reîncarcă lista', () async {
    final month = container.read(selectedMonthProvider);

    await container
        .read(savingsActionsProvider)
        .save(
          SavingsEntryInput(
            date: DateTime(2026, 12, 28),
            kind: SavingsKind.withdrawal,
            amount: '100.00',
            person: 'u-1',
          ),
        );
    await container.read(savingsProvider.future);

    expect(api.sent.single['amount'], '-100.00');
    expect(api.fetches, 2);
    expect(container.read(selectedMonthProvider), month);
  });

  test('ștergerea reîncarcă lista', () async {
    await container.read(savingsActionsProvider).delete(_entry);
    await container.read(savingsProvider.future);

    expect(api.deleted, ['s-1']);
    expect(api.fetches, 2);
  });

  test('soldul negativ: eroarea ajunge la ecran, fără reîncărcare', () async {
    api.error = const ApiException(
      'Soldul economiilor nu poate deveni negativ.',
      statusCode: 400,
    );

    await expectLater(
      container.read(savingsActionsProvider).delete(_entry),
      throwsA(isA<ApiException>()),
    );
    expect(api.fetches, 1);
  });
}
