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
  FakeAuthApi({this.user, this.error});

  final User? user;
  final ApiException? error;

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
}
