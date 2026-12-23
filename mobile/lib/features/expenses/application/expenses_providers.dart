import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/months.dart';
import '../data/expense.dart';
import '../data/expenses_api.dart';

final _log = Logger('Expenses');

/// Luna afișată în lista de cheltuieli; se păstrează cât timp aplicația e deschisă.
class SelectedExpensesMonth extends Notifier<YearMonth> {
  @override
  YearMonth build() => YearMonth.current();

  void previous() => select(state.shift(-1));

  void next() => select(state.shift(1));

  void select(YearMonth month) {
    if (month == state) return;
    _log.fine('Luna aleasă: $month');
    state = month;
  }
}

final selectedExpensesMonthProvider =
    NotifierProvider<SelectedExpensesMonth, YearMonth>(
      SelectedExpensesMonth.new,
    );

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
    _ref.read(selectedExpensesMonthProvider.notifier).select(month);
  }
}

final expenseActionsProvider = Provider<ExpenseActions>(ExpenseActions.new);
