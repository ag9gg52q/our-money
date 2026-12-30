import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:our_money/features/auth/application/auth_controller.dart';
import 'package:our_money/features/auth/data/user.dart';
import 'package:our_money/features/lookups/application/lookups_providers.dart';
import 'package:our_money/features/lookups/data/lookups.dart';
import 'package:our_money/features/savings/application/savings_providers.dart';
import 'package:our_money/features/savings/data/savings_entry.dart';
import 'package:our_money/features/savings/presentation/savings_entry_form_screen.dart';
import 'package:our_money/features/savings/presentation/savings_screen.dart';

class _FakeAuth extends AuthController {
  @override
  Future<User?> build() async => const User(
    id: 'u-1',
    username: 'ana',
    email: '',
    firstName: '',
    lastName: '',
    role: 'admin',
  );
}

SavingsEntry _entry(String id, String amount, {String note = ''}) =>
    SavingsEntry(
      id: id,
      date: DateTime(2026, 12, 10),
      amount: amount,
      note: note,
      person: 'u-1',
      personName: 'ana',
    );

Widget _app(Widget child, {List<SavingsEntry> entries = const []}) =>
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(_FakeAuth.new),
        savingsProvider.overrideWith(
          (ref) async => SavingsOverview(
            entries: entries,
            balance: '1300.00',
            deposits: '1500.00',
            withdrawals: '-200.00',
          ),
        ),
        membersProvider.overrideWith(
          (ref) async => const [Member(id: 'u-1', username: 'ana')],
        ),
      ],
      child: MaterialApp(
        locale: const Locale('ro'),
        supportedLocales: const [Locale('ro')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: child,
      ),
    );

void main() {
  setUpAll(() => initializeDateFormatting('ro'));

  testWidgets('soldul, rezumatul și rândurile verde / roșu', (tester) async {
    await tester.pumpWidget(
      _app(
        const SavingsScreen(),
        entries: [
          _entry('s-1', '1500.00', note: 'Prima'),
          _entry('s-2', '-200.00'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sold economii'), findsOneWidget);
    expect(find.text('1.300,00 lei'), findsOneWidget);
    expect(
      find.text('Depuneri 1.500,00 lei · Retrageri 200,00 lei'),
      findsOneWidget,
    );
    expect(find.text('Depunere'), findsOneWidget);
    expect(find.text('Retragere'), findsOneWidget);
    expect(find.text('+1.500,00 lei'), findsOneWidget);
    expect(find.text('−200,00 lei'), findsOneWidget);
    expect(find.text('Prima'), findsOneWidget);
  });

  testWidgets('listă goală', (tester) async {
    await tester.pumpWidget(_app(const SavingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Nu există încă nicio operațiune.'), findsOneWidget);
  });

  testWidgets('operațiune nouă: depunere implicită, validare', (tester) async {
    await tester.pumpWidget(_app(const SavingsEntryFormScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Operațiune nouă'), findsOneWidget);
    final segments = tester.widget<SegmentedButton<SavingsKind>>(
      find.byType(SegmentedButton<SavingsKind>),
    );
    expect(segments.selected, {SavingsKind.deposit});
    expect(find.text('ana'), findsOneWidget);

    await tester.tap(find.text('Salvează'));
    await tester.pumpAndSettle();
    expect(find.text('Acest câmp nu poate fi gol.'), findsOneWidget);
  });

  testWidgets('editarea unei retrageri: tipul Retragere, suma fără semn', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(SavingsEntryFormScreen(entry: _entry('s-2', '-200.00'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Editează operațiunea'), findsOneWidget);
    final segments = tester.widget<SegmentedButton<SavingsKind>>(
      find.byType(SegmentedButton<SavingsKind>),
    );
    expect(segments.selected, {SavingsKind.withdrawal});
    expect(find.text('200,00'), findsOneWidget);

    await tester.tap(find.byTooltip('Șterge'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ștergi retragerea de 200,00 lei din 10 dec. 2026. '
        'Acțiunea nu poate fi anulată.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Anulează'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
