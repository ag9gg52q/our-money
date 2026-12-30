import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/core/api/api_exception.dart';
import 'package:our_money/core/storage/token_storage.dart';
import 'package:our_money/features/auth/application/auth_controller.dart';
import 'package:our_money/features/auth/data/auth_api.dart';
import 'package:our_money/features/auth/data/user.dart';

/// Stocare în memorie în locul celei securizate (care are nevoie de telefon).
class FakeTokenStorage implements TokenStorage {
  FakeTokenStorage([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> save(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

/// API fals: `me/` răspunde cu userul dat sau aruncă eroarea dată.
class FakeAuthApi implements AuthApi {
  FakeAuthApi({this.user, this.error, this.newToken});

  final User? user;
  final ApiException? error;
  final String? newToken;

  @override
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (currentPassword != 'veche') {
      throw const ApiException(
        'Parola actuală este greșită.',
        statusCode: 400,
        fieldErrors: {
          'current_password': ['Parola actuală este greșită.'],
        },
      );
    }
    return newToken;
  }

  @override
  Future<User> fetchMe() async {
    if (error != null) throw error!;
    return user!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _user = User(
  id: 'u-1',
  username: 'ana',
  email: '',
  firstName: '',
  lastName: '',
  role: 'user',
);

ProviderContainer _container(TokenStorage storage, AuthApi api) {
  final container = ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(storage),
      authApiProvider.overrideWithValue(api),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('fără token → nelogat, fără cerere la server', () async {
    final container = _container(FakeTokenStorage(), FakeAuthApi());

    expect(await container.read(authControllerProvider.future), isNull);
  });

  test('token valid → sesiunea e restabilită', () async {
    final container = _container(
      FakeTokenStorage('abc'),
      FakeAuthApi(user: _user),
    );

    expect(await container.read(authControllerProvider.future), _user);
  });

  test('token respins (403) → token șters, nelogat', () async {
    final storage = FakeTokenStorage('abc');
    final container = _container(
      storage,
      FakeAuthApi(error: const ApiException('Neautorizat', statusCode: 403)),
    );

    expect(await container.read(authControllerProvider.future), isNull);
    expect(storage.token, isNull);
  });

  test('server indisponibil → eroare, token păstrat', () async {
    final storage = FakeTokenStorage('abc');
    final container = _container(
      storage,
      FakeAuthApi(error: const ApiException('Nu se poate conecta la server.')),
    );

    await expectLater(
      container.read(authControllerProvider.future),
      throwsA(isA<ApiException>()),
    );
    expect(storage.token, 'abc');
  });

  test(
    'schimbarea parolei salvează token-ul nou (telefonul rămâne logat)',
    () async {
      final storage = FakeTokenStorage('vechi');
      final container = _container(
        storage,
        FakeAuthApi(user: _user, newToken: 'nou'),
      );
      await container.read(authControllerProvider.future);

      await container
          .read(authControllerProvider.notifier)
          .changePassword(
            currentPassword: 'veche',
            newPassword: 'NouaParola1!',
          );

      expect(storage.token, 'nou');
      expect(container.read(authControllerProvider).value, _user);
    },
  );

  test(
    'parola actuală greșită: eroarea ajunge la ecran, token-ul rămâne',
    () async {
      final storage = FakeTokenStorage('vechi');
      final container = _container(
        storage,
        FakeAuthApi(user: _user, newToken: 'nou'),
      );
      await container.read(authControllerProvider.future);

      await expectLater(
        container
            .read(authControllerProvider.notifier)
            .changePassword(currentPassword: 'gresita', newPassword: 'x'),
        throwsA(isA<ApiException>()),
      );
      expect(storage.token, 'vechi');
    },
  );
}
