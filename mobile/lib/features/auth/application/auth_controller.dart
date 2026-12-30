import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_api.dart';
import '../data/user.dart';

final _log = Logger('AuthController');

class AuthController extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    final storage = ref.watch(tokenStorageProvider);
    final api = ref.watch(authApiProvider);

    final token = await storage.read();
    if (token == null) {
      _log.fine('Niciun token salvat: utilizator nelogat.');
      return null;
    }

    try {
      final user = await api.fetchMe();
      _log.info('Sesiune restabilită pentru userul ${user.id}.');
      return user;
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        _log.info('Token-ul salvat nu mai e valid; sesiunea s-a încheiat.');
        await storage.clear();
        return null;
      }
      _log.warning('Sesiunea nu a putut fi verificată: ${error.message}');
      rethrow;
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    try {
      final result = await ref
          .read(authApiProvider)
          .login(username: username, password: password);
      await ref.read(tokenStorageProvider).save(result.token);
      _log.info('Login reușit pentru userul ${result.user.id}.');
      state = AsyncData(result.user);
    } on ApiException catch (error) {
      _log.warning('Login eșuat (${error.statusCode}): ${error.message}');
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await ref.read(authApiProvider).logout();
    } on ApiException catch (error) {
      _log.warning(
        'Token-ul nu a putut fi șters pe server (${error.statusCode}); '
        'îl șterg doar local.',
      );
    }
    await ref.read(tokenStorageProvider).clear();
    _log.info('Logout.');
    state = const AsyncData(null);
  }

  /// Schimbă parola și salvează token-ul nou primit de la server: telefonul rămâne logat,
  /// iar orice alt dispozitiv cu token-ul vechi e delogat.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final token = await ref
          .read(authApiProvider)
          .changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
      if (token != null) await ref.read(tokenStorageProvider).save(token);
      _log.info('Parolă schimbată pentru userul ${state.value?.id}.');
    } on ApiException catch (error) {
      _log.warning(
        'Schimbarea parolei a eșuat (${error.statusCode}): ${error.message}',
      );
      rethrow;
    }
  }

  bool _recheckInProgress = false;

  /// Re-verifică sesiunea după un 401 / 403 pe un endpoint de date; dă logout doar dacă și
  /// `auth/me/` respinge token-ul. Mai multe cereri respinse deodată produc o singură verificare.
  Future<void> handleAuthError() async {
    if (_recheckInProgress) {
      _log.fine('Re-verificarea sesiunii e deja în curs.');
      return;
    }
    _recheckInProgress = true;
    try {
      final user = await ref.read(authApiProvider).fetchMe();
      _log.fine('Sesiunea e validă; răspunsul a fost o lipsă de permisiune.');
      state = AsyncData(user);
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        _log.info('Sesiunea a expirat; logout local.');
        await ref.read(tokenStorageProvider).clear();
        state = const AsyncData(null);
      } else {
        _log.warning('Sesiunea nu a putut fi re-verificată: ${error.message}');
      }
    } finally {
      _recheckInProgress = false;
    }
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, User?>(
  AuthController.new,
  retry: (retryCount, error) => null,
);
