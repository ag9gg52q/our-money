import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:our_money/core/api/api_exception.dart';
import 'package:our_money/core/forms/validators.dart';
import 'package:our_money/features/account/application/account_actions.dart';
import 'package:our_money/features/account/data/account_api.dart';
import 'package:our_money/features/account/presentation/change_password_screen.dart';
import 'package:our_money/features/account/presentation/more_screen.dart';
import 'package:our_money/features/auth/application/auth_controller.dart';
import 'package:our_money/features/auth/data/user.dart';

const _admin = User(
  id: 'u-1',
  username: 'ana',
  email: '',
  firstName: 'Ana',
  lastName: 'Pop',
  role: 'admin',
  household: Household(id: 'h-1', name: 'Familia Pop'),
);

/// Controller fals: numără câte ori s-a construit (ieșirea îl invalidează) și logout-urile.
class _FakeAuth extends AuthController {
  static var builds = 0;
  static var logouts = 0;

  @override
  Future<User?> build() async {
    builds++;
    return _admin;
  }

  @override
  Future<void> logout() async {
    logouts++;
    state = const AsyncData(null);
  }
}

class _FakeAccountApi implements AccountApi {
  _FakeAccountApi({this.error});

  final ApiException? error;
  var calls = 0;

  @override
  Future<void> leaveHousehold() async {
    calls++;
    if (error != null) throw error!;
  }
}

Widget _app(Widget child, {AccountApi? api}) => ProviderScope(
  overrides: [
    authControllerProvider.overrideWith(_FakeAuth.new),
    if (api != null) accountApiProvider.overrideWithValue(api),
  ],
  child: MaterialApp(home: Scaffold(body: child)),
);

void main() {
  setUp(() {
    _FakeAuth.builds = 0;
    _FakeAuth.logouts = 0;
  });

  test('confirmarea parolei', () {
    expect(validatePasswordConfirmation('', 'abc'), emptyFieldMessage);
    expect(validatePasswordConfirmation('abd', 'abc'), passwordMismatchMessage);
    expect(validatePasswordConfirmation('abc', 'abc'), isNull);
  });

  test('ieșirea din gospodărie re-verifică contul', () async {
    final api = _FakeAccountApi();
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(_FakeAuth.new),
        accountApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(container.dispose);
    container.listen(authControllerProvider, (_, _) {});
    await container.read(authControllerProvider.future);

    await container.read(accountActionsProvider).leaveHousehold();
    await container.read(authControllerProvider.future);

    expect(api.calls, 1);
    expect(_FakeAuth.builds, 2);
  });

  testWidgets('„Mai mult”: cardul contului și cele trei acțiuni', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const MoreScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Ana Pop'), findsOneWidget);
    expect(find.text('ana'), findsOneWidget);
    expect(find.text('Familia Pop · Administrator'), findsOneWidget);
    expect(find.text('Schimbă parola'), findsOneWidget);
    expect(find.text('Ieși din gospodărie'), findsOneWidget);
    expect(find.text('Ieși din cont'), findsOneWidget);
  });

  testWidgets('refuzul ieșirii apare ca mesaj', (tester) async {
    final api = _FakeAccountApi(
      error: const ApiException(
        'Promovează alt membru la administrator înainte să ieși.',
        statusCode: 400,
      ),
    );
    await tester.pumpWidget(_app(const MoreScreen(), api: api));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ieși din gospodărie'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ieși din gospodăria Familia Pop. '
        'Datele introduse de tine rămân în gospodărie.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, 'Ieși din gospodărie'));
    await tester.pumpAndSettle();

    expect(api.calls, 1);
    expect(
      find.text('Promovează alt membru la administrator înainte să ieși.'),
      findsOneWidget,
    );
  });

  testWidgets('ieșirea din cont cere confirmare', (tester) async {
    await tester.pumpWidget(_app(const MoreScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ieși din cont'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renunță'));
    await tester.pumpAndSettle();
    expect(_FakeAuth.logouts, 0);

    await tester.tap(find.text('Ieși din cont'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Ieși din cont'));
    await tester.pumpAndSettle();
    expect(_FakeAuth.logouts, 1);
  });

  testWidgets('schimbarea parolei: câmpuri obligatorii și confirmarea', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const ChangePasswordScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvează'));
    await tester.pumpAndSettle();
    expect(find.text(emptyFieldMessage), findsNWidgets(3));

    await tester.enterText(find.byType(TextFormField).at(0), 'veche');
    await tester.enterText(find.byType(TextFormField).at(1), 'NouaParola1!');
    await tester.enterText(find.byType(TextFormField).at(2), 'Alta');
    await tester.tap(find.text('Salvează'));
    await tester.pumpAndSettle();
    expect(find.text(passwordMismatchMessage), findsOneWidget);
  });

  testWidgets('fiecare câmp de parolă are ochiul lui', (tester) async {
    await tester.pumpWidget(_app(const ChangePasswordScreen()));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Arată parola'), findsNWidgets(3));
    await tester.tap(find.byTooltip('Arată parola').first);
    await tester.pumpAndSettle();
    // Doar primul câmp devine vizibil.
    expect(find.byTooltip('Ascunde parola'), findsOneWidget);
    expect(find.byTooltip('Arată parola'), findsNWidgets(2));
  });
}
