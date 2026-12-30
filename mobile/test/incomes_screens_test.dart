import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:our_money/core/format/months.dart';
import 'package:our_money/core/format/text.dart';
import 'package:our_money/features/auth/application/auth_controller.dart';
import 'package:our_money/features/auth/data/user.dart';
import 'package:our_money/features/incomes/application/incomes_providers.dart';
import 'package:our_money/features/incomes/data/income.dart';
import 'package:our_money/features/incomes/presentation/income_form_screen.dart';
import 'package:our_money/features/incomes/presentation/incomes_screen.dart';
import 'package:our_money/features/lookups/application/lookups_providers.dart';
import 'package:our_money/features/lookups/data/lookups.dart';

User _user(String role) => User(
  id: 'u-1',
  username: 'ana',
  email: '',
  firstName: '',
  lastName: '',
  role: role,
);

class _FakeAuth extends AuthController {
  _FakeAuth(this.role);

  final String role;

  @override
  Future<User?> build() async => _user(role);
}

Income _income(
  String id,
  DateTime date, {
  String source = 's-1',
  String sourceName = 'Salariu',
  String note = '',
}) => Income(
  id: id,
  date: date,
  amount: '5400.00',
  note: note,
  person: 'u-1',
  personName: 'ana',
  incomeSource: source,
  incomeSourceName: sourceName,
);

Widget _app(
  Widget child, {
  List<Income> incomes = const [],
  String role = 'admin',
}) {
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuth(role)),
      monthIncomesProvider(YearMonth.current()).overrideWith(
        (ref) async => IncomeList(incomes: incomes, total: '10800.00'),
      ),
      incomeSourcesProvider.overrideWith(
        (ref) async => const [
          IncomeSource(id: 's-1', name: 'Salariu', isActive: true),
          IncomeSource(id: 's-2', name: 'Chirie veche', isActive: false),
        ],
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
}

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() => initializeDateFormatting('ro'));

  testWidgets('lista: totalul, numărul, gruparea și nota', (tester) async {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, 1);
    await tester.pumpWidget(
      _app(
        const IncomesScreen(),
        incomes: [
          _income('i-1', day, note: 'Salariul pe noiembrie'),
          _income('i-2', day, source: 's-3', sourceName: 'Bonus'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total venituri'), findsOneWidget);
    expect(find.text('10.800,00 lei'), findsOneWidget);
    expect(find.text('2 venituri'), findsOneWidget);
    expect(find.text('Salariu'), findsOneWidget);
    expect(find.text('Bonus'), findsOneWidget);
    expect(find.text('Salariul pe noiembrie'), findsOneWidget);
    expect(find.text('+5.400,00 lei'), findsNWidgets(2));
    expect(find.text(capitalize(formatDayHeader(day))), findsOneWidget);
  });

  testWidgets('lista goală', (tester) async {
    await tester.pumpWidget(_app(const IncomesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Niciun venit în luna aceasta.'), findsOneWidget);
  });

  testWidgets('formular nou: persoana implicită și validarea', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(const IncomeFormScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Adaugă venit'), findsOneWidget);
    expect(find.text('ana'), findsOneWidget);
    await tester.tap(find.text('Salvează'));
    await tester.pumpAndSettle();
    // Sursa și suma lipsesc.
    expect(find.text('Acest câmp nu poate fi gol.'), findsNWidgets(2));
  });

  testWidgets('editare: sursa inactivă curentă rămâne, ștergere', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(
      _app(
        IncomeFormScreen(
          income: _income(
            'i-9',
            DateTime(2026, 11, 5),
            source: 's-2',
            sourceName: 'Chirie veche',
            note: 'Ultima chirie',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Editează venitul'), findsOneWidget);
    expect(find.text('Chirie veche'), findsOneWidget);
    expect(find.text('Ultima chirie'), findsOneWidget);
    expect(find.text('5400,00'), findsOneWidget);

    await tester.tap(find.byTooltip('Șterge'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ștergi venitul de 5.400,00 lei din 5 nov. 2026 (Chirie veche). '
        'Acțiunea nu poate fi anulată.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Anulează'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('adminul vede butonul „Economii”', (tester) async {
    await tester.pumpWidget(_app(const IncomesScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Economii'), findsOneWidget);
  });

  testWidgets('userul simplu nu vede butonul „Economii”', (tester) async {
    await tester.pumpWidget(_app(const IncomesScreen(), role: 'user'));
    await tester.pumpAndSettle();
    expect(find.text('Economii'), findsNothing);
  });
}
