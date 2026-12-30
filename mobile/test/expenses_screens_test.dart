import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:our_money/core/format/months.dart';
import 'package:our_money/features/auth/application/auth_controller.dart';
import 'package:our_money/features/auth/data/user.dart';
import 'package:our_money/features/expenses/application/expenses_providers.dart';
import 'package:our_money/features/expenses/data/expense.dart';
import 'package:our_money/features/expenses/presentation/expense_form_screen.dart';
import 'package:our_money/features/expenses/presentation/expenses_screen.dart';
import 'package:our_money/features/lookups/application/lookups_providers.dart';
import 'package:our_money/features/lookups/data/lookups.dart';

const _user = User(
  id: 'u-1',
  username: 'ana',
  email: '',
  firstName: '',
  lastName: '',
  role: 'admin',
);

class _FakeAuth extends AuthController {
  @override
  Future<User?> build() async => _user;
}

Expense _expense(
  String id,
  DateTime date, {
  String store = 'Lidl',
  bool debts = false,
  String note = '',
  String link = '',
}) => Expense(
  id: id,
  date: date,
  amount: '1234.50',
  store: store,
  note: note,
  link: link,
  person: 'u-1',
  personName: 'ana',
  category: 'c-1',
  categoryName: 'Mâncare',
  subcategory: 's-1',
  subcategoryName: 'Supermarket',
  debts: debts
      ? const [
          ExpenseDebt(
            id: 'd-1',
            debtor: null,
            debtorName: 'Ion',
            debtorLabel: 'Ion',
            amount: '100.00',
            status: 'open',
          ),
        ]
      : const [],
);

Widget _app(Widget child, {List<Expense> expenses = const []}) {
  final month = YearMonth.current();
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(_FakeAuth.new),
      monthExpensesProvider(month).overrideWith(
        (ref) async => ExpenseList(
          expenses: expenses,
          total: '2469.00',
          openDebtsCount: expenses.isEmpty ? 0 : 3,
        ),
      ),
      categoriesProvider.overrideWith(
        (ref) async => const [
          Category(id: 'c-1', name: 'Mâncare', isActive: true),
          Category(id: 'c-2', name: 'Veche', isActive: false),
        ],
      ),
      subcategoriesProvider.overrideWith(
        (ref, categoryId) async => const [
          Subcategory(id: 's-1', name: 'Supermarket', isActive: true),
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

/// Ecran înalt, ca tot formularul să fie construit (ListView construiește doar ce se vede).
void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() => initializeDateFormatting('ro'));

  testWidgets('lista: totalul, numărul și gruparea pe zile', (tester) async {
    final today = DateTime.now();
    final day = DateTime(today.year, today.month, 1);
    await tester.pumpWidget(
      _app(
        const ExpensesScreen(),
        expenses: [
          _expense('e-1', day, store: 'Lidl'),
          _expense(
            'e-2',
            day,
            store: 'Mega',
            debts: true,
            note: 'Cadou pentru Ioana',
            link: 'https://bon.ro/123',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2.469,00 lei'), findsOneWidget);
    expect(find.text('2 cheltuieli'), findsOneWidget);
    expect(find.text('Datorii deschise'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Lidl'), findsOneWidget);
    expect(find.text('Mega'), findsOneWidget);
    // Un singur antet pentru ziua cu două cheltuieli.
    final header = formatDayHeader(day);
    expect(
      find.text('${header[0].toUpperCase()}${header.substring(1)}'),
      findsOneWidget,
    );
    expect(find.byTooltip('Are datorii deschise'), findsOneWidget);
    // Nota și bonul se văd direct în listă, doar la cheltuiala care le are.
    expect(find.text('Cadou pentru Ioana'), findsOneWidget);
    expect(find.text('Bon'), findsOneWidget);
  });

  testWidgets('lista goală', (tester) async {
    await tester.pumpWidget(_app(const ExpensesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Nicio cheltuială în luna aceasta.'), findsOneWidget);
  });

  testWidgets('formular nou: validare la salvare fără date', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(const ExpenseFormScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Adaugă cheltuială'), findsOneWidget);
    // Persoana e precompletată cu userul logat; categoria inactivă lipsește.
    expect(find.text('ana'), findsOneWidget);
    await tester.tap(find.text('Categorie'));
    await tester.pumpAndSettle();
    expect(find.text('Veche'), findsNothing);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvează'));
    await tester.pumpAndSettle();
    // Categorie, subcategorie, magazin, sumă.
    expect(find.text('Acest câmp nu poate fi gol.'), findsNWidgets(4));
  });

  testWidgets('editare: câmpuri completate, datoria deschisă, ștergere', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(
      _app(
        ExpenseFormScreen(
          expense: _expense(
            'e-1',
            DateTime(2026, 12, 23),
            debts: true,
            note: 'Cadou',
            link: 'https://bon.ro/1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Editează cheltuiala'), findsOneWidget);
    // Datoria deschisă pornește ca rând: bifa activă, „Altcineva” cu numele și suma.
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
    expect(find.text('Altcineva'), findsOneWidget);
    expect(find.text('Ion'), findsOneWidget);
    expect(find.text('100,00'), findsOneWidget);
    expect(find.text('Supermarket'), findsOneWidget);
    expect(find.text('1234,50'), findsOneWidget);
    expect(find.text('Cadou'), findsOneWidget);
    expect(find.byTooltip('Deschide bonul'), findsOneWidget);

    await tester.tap(find.byTooltip('Șterge'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Ștergi cheltuiala de 1.234,50 lei din 23 dec. 2026'),
      findsOneWidget,
    );
    await tester.tap(find.text('Anulează'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('formular nou: bifa datoriilor adaugă un rând validat', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(const ExpenseFormScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Cine datorează'), findsNothing);
    await tester.tap(find.text('Alții îmi datorează o parte'));
    await tester.pumpAndSettle();
    expect(find.text('Cine datorează'), findsOneWidget);

    // Plătitorul (ana) nu apare printre datornici; „Altcineva” cere un nume.
    await tester.tap(find.text('Alege persoana'));
    await tester.pumpAndSettle();
    expect(find.text('ana'), findsOneWidget); // doar câmpul Persoană
    await tester.tap(find.text('Altcineva').last);
    await tester.pumpAndSettle();
    expect(find.text('Nume'), findsOneWidget);

    await tester.tap(find.text('Adaugă persoană'));
    await tester.pumpAndSettle();
    expect(find.text('Cine datorează'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Șterge persoana').last);
    await tester.pumpAndSettle();
    expect(find.text('Cine datorează'), findsOneWidget);

    await tester.tap(find.text('Salvează'));
    await tester.pumpAndSettle();
    // Categorie, subcategorie, magazin, suma cheltuielii + numele și suma datoriei.
    expect(find.text('Acest câmp nu poate fi gol.'), findsNWidgets(6));
  });
}
