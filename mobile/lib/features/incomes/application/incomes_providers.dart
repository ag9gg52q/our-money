import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/months.dart';
import '../../../core/state/selected_month.dart';
import '../data/income.dart';
import '../data/incomes_api.dart';

final _log = Logger('Incomes');

/// Veniturile unei luni. `autoDispose`: o lună părăsită nu mai ține date în memorie.
/// Fără reîncercare automată, ca eroarea să apară imediat, cu butonul „Reîncearcă”.
final monthIncomesProvider = FutureProvider.autoDispose
    .family<IncomeList, YearMonth>(
      (ref, month) => ref.watch(incomesApiProvider).fetchMonth(month),
      retry: (retryCount, error) => null,
    );

/// Acțiunile care modifică venituri: după fiecare, listele se reîncarcă.
class IncomeActions {
  IncomeActions(this._ref);

  final Ref _ref;

  /// Adaugă (fără [id]) sau editează (cu [id]) și arată apoi luna venitului salvat
  /// (luna e comună, deci și tab-ul Cheltuieli trece pe ea).
  Future<Income> save(IncomeInput input, {String? id}) async {
    final api = _ref.read(incomesApiProvider);
    try {
      final income = id == null
          ? await api.create(input)
          : await api.update(id, input);
      _log.info(
        '${id == null ? 'Venit adăugat' : 'Venit editat'}: '
        '${income.id} (${YearMonth.of(income.date)})',
      );
      _afterChange(YearMonth.of(income.date));
      return income;
    } on ApiException catch (error) {
      _log.warning(
        'Salvarea venitului a eșuat (${error.statusCode}): ${error.message}',
      );
      rethrow;
    }
  }

  Future<void> delete(Income income) async {
    try {
      await _ref.read(incomesApiProvider).delete(income.id);
      _log.info('Venit șters: ${income.id}');
      _afterChange(YearMonth.of(income.date));
    } on ApiException catch (error) {
      _log.warning(
        'Ștergerea venitului ${income.id} a eșuat '
        '(${error.statusCode}): ${error.message}',
      );
      rethrow;
    }
  }

  void _afterChange(YearMonth month) {
    _ref.invalidate(monthIncomesProvider);
    _ref.read(selectedMonthProvider.notifier).select(month);
  }
}

final incomeActionsProvider = Provider<IncomeActions>(IncomeActions.new);
