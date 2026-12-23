import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logging/logging.dart';

final _log = Logger('TokenStorage');

class TokenStorage {
  TokenStorage(this._storage);
  static const _key = 'auth_token';

  final FlutterSecureStorage _storage;

  Future<String?> read() async {
    final token = await _storage.read(key: _key);
    _log.fine(token == null ? 'Niciun token salvat.' : 'Token găsit.');
    return token;
  }

  Future<void> save(String token) async {
    await _storage.write(key: _key, value: token);
    _log.fine('Token salvat.');
  }

  Future<void> clear() async {
    await _storage.delete(key: _key);
    _log.fine('Token șters.');
  }
}

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => TokenStorage(const FlutterSecureStorage()),
);
