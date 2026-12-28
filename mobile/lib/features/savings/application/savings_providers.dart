import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_exception.dart';
import '../data/savings_api.dart';
import '../data/savings_entry.dart';

final _log = Logger('Savings');

/// Soldul și operațiunile. Fără reîncercare automată, ca eroarea să apară imediat.
final savingsProvider = FutureProvider.autoDispose<SavingsOverview>(
  (ref) => ref.watch(savingsApiProvider).fetch(),
  retry: (retryCount, error) => null,
);

/// Adăugarea, editarea și ștergerea operațiunilor. Economiile nu afectează cheltuielile
/// sau veniturile, deci se reîncarcă doar lista lor; luna comună nu se schimbă.
class SavingsActions {
  SavingsActions(this._ref);

  final Ref _ref;

  Future<SavingsEntry> save(SavingsEntryInput input, {String? id}) async {
    final api = _ref.read(savingsApiProvider);
    try {
      final entry = id == null
          ? await api.create(input)
          : await api.update(id, input);
      _log.info(
        '${id == null ? 'Operațiune adăugată' : 'Operațiune editată'}: '
        '${entry.id} (${entry.kind.name})',
      );
      _ref.invalidate(savingsProvider);
      return entry;
    } on ApiException catch (error) {
      _log.warning(
        'Salvarea operațiunii a eșuat (${error.statusCode}): ${error.message}',
      );
      rethrow;
    }
  }

  Future<void> delete(SavingsEntry entry) async {
    try {
      await _ref.read(savingsApiProvider).delete(entry.id);
      _log.info('Operațiune ștearsă: ${entry.id}');
      _ref.invalidate(savingsProvider);
    } on ApiException catch (error) {
      _log.warning(
        'Ștergerea operațiunii ${entry.id} a eșuat '
        '(${error.statusCode}): ${error.message}',
      );
      rethrow;
    }
  }
}

final savingsActionsProvider = Provider<SavingsActions>(SavingsActions.new);
