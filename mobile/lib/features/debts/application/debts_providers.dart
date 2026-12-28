import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/months.dart';
import '../../expenses/application/expenses_providers.dart';
import '../../incomes/application/incomes_providers.dart';
import '../data/debts_api.dart';
import '../data/open_debt.dart';

final _log = Logger('Debts');

/// Datoriile deschise. Fără reîncercare automată, ca eroarea să apară imediat.
final openDebtsProvider = FutureProvider.autoDispose<List<OpenDebt>>(
  (ref) => ref.watch(debtsApiProvider).fetchOpen(),
  retry: (retryCount, error) => null,
);

/// Întoarcerea și anularea unei datorii.
class DebtActions {
  DebtActions(this._ref);

  final Ref _ref;

  /// Serverul închide datoria, creează venitul „Datorie” pentru plătitor și, pentru un
  /// datornic membru, cheltuiala lui — deci se reîncarcă și listele de cheltuieli și venituri.
  Future<void> settle(
    OpenDebt debt, {
    required String amount,
    required DateTime date,
  }) async {
    try {
      await _ref
          .read(debtsApiProvider)
          .settle(debt.id, amount: amount, date: date);
      _log.info('Datorie întoarsă: ${debt.id} (${formatApiDate(date)})');
      _afterChange();
    } on ApiException catch (error) {
      _log.warning(
        'Întoarcerea datoriei ${debt.id} a eșuat '
        '(${error.statusCode}): ${error.message}',
      );
      rethrow;
    }
  }

  Future<void> cancel(OpenDebt debt) async {
    try {
      await _ref.read(debtsApiProvider).cancel(debt.id);
      _log.info('Datorie anulată: ${debt.id}');
      _afterChange();
    } on ApiException catch (error) {
      _log.warning(
        'Anularea datoriei ${debt.id} a eșuat '
        '(${error.statusCode}): ${error.message}',
      );
      rethrow;
    }
  }

  /// Luna comună rămâne aceeași: utilizatorul e în lista de datorii, nu într-o lună anume.
  void _afterChange() {
    _ref
      ..invalidate(openDebtsProvider)
      ..invalidate(monthExpensesProvider)
      ..invalidate(monthIncomesProvider);
  }
}

final debtActionsProvider = Provider<DebtActions>(DebtActions.new);
