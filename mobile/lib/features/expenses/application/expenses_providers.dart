import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/months.dart';
import '../../../core/state/selected_month.dart';
import '../data/expense.dart';
import '../data/expenses_api.dart';

final _log = Logger('Expenses');

/// Cheltuielile unei luni. `autoDispose`: o lună părăsită nu mai ține date în memorie.
/// Fără reîncercare automată, ca eroarea să apară imediat, cu butonul „Reîncearcă”.
final monthExpensesProvider = FutureProvider.autoDispose
    .family<ExpenseList, YearMonth>(
      (ref, month) => ref.watch(expensesApiProvider).fetchMonth(month),
      retry: (retryCount, error) => null,
    );

/// Acțiunile care modifică cheltuieli: după fiecare, listele se reîncarcă.
class ExpenseActions {
  ExpenseActions(this._ref);

  final Ref _ref;

  /// Adaugă (fără [id]) sau editează (cu [id]) și arată apoi luna cheltuielii salvate.
  Future<Expense> save(ExpenseInput input, {String? id}) async {
    final api = _ref.read(expensesApiProvider);
    try {
      final expense = id == null
          ? await api.create(input)
          : await api.update(id, input);
      _log.info(
        '${id == null ? 'Cheltuială adăugată' : 'Cheltuială editată'}: '
        '${expense.id} (${YearMonth.of(expense.date)})',
      );
      _afterChange(YearMonth.of(expense.date));
      return expense;
    } on ApiException catch (error) {
      _log.warning(
        'Salvarea cheltuielii a eșuat (${error.statusCode}): ${error.message}',
      );
      rethrow;
    }
  }

  Future<void> delete(Expense expense) async {
    try {
      await _ref.read(expensesApiProvider).delete(expense.id);
      _log.info('Cheltuială ștearsă: ${expense.id}');
      _afterChange(YearMonth.of(expense.date));
    } on ApiException catch (error) {
      _log.warning(
        'Ștergerea cheltuielii ${expense.id} a eșuat '
        '(${error.statusCode}): ${error.message}',
      );
      rethrow;
    }
  }

  void _afterChange(YearMonth month) {
    _ref.invalidate(monthExpensesProvider);
    _ref.read(selectedMonthProvider.notifier).select(month);
  }
}

final expenseActionsProvider = Provider<ExpenseActions>(ExpenseActions.new);
