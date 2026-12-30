import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_exception.dart';
import '../../auth/application/auth_controller.dart';
import '../data/account_api.dart';

final _log = Logger('Account');

class AccountActions {
  AccountActions(this._ref);

  final Ref _ref;

  /// După ieșire, contul se re-verifică (`auth/me/`): userul nu mai are rol, iar router-ul
  /// îl duce pe ecranul „Finalizează pe site”.
  Future<void> leaveHousehold() async {
    try {
      await _ref.read(accountApiProvider).leaveHousehold();
      _log.info('Userul a ieșit din gospodărie.');
      _ref.invalidate(authControllerProvider);
    } on ApiException catch (error) {
      _log.warning(
        'Ieșirea din gospodărie a fost refuzată (${error.statusCode}): '
        '${error.message}',
      );
      rethrow;
    }
  }
}

final accountActionsProvider = Provider<AccountActions>(AccountActions.new);
