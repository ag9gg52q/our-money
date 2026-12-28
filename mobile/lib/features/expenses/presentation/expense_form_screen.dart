import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';
import '../../../core/format/months.dart';
import '../../../core/forms/validators.dart';
import '../../../core/open_link.dart';
import '../../../core/widgets/form_parts.dart';
import '../../../core/widgets/status_views.dart';
import '../../auth/application/auth_controller.dart';
import '../../lookups/application/lookups_providers.dart';
import '../../lookups/data/lookups.dart';
import '../application/expenses_providers.dart';
import '../data/expense.dart';
import 'debt_errors.dart';
import 'debt_rows.dart';
import 'expense_form_logic.dart';

final _log = Logger('ExpenseFormScreen');

/// Adăugarea (fără [expense]) sau editarea unei cheltuieli, cu ștergere în modul editare.
class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, this.expense});

  final Expense? expense;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _store;
  late final TextEditingController _note;
  late final TextEditingController _link;
  late final TextEditingController _amount;

  late DateTime _date;
  String? _categoryId;
  String? _subcategoryId;
  String? _personId;

  /// Rândurile de datorii (pornesc din datoriile deschise ale cheltuielii editate).
  late final List<DebtRowState> _debtRows;
  late bool _hasDebts;

  bool _submitting = false;
  ApiException? _error;

  Expense? get _expense => widget.expense;
  bool get _isEdit => _expense != null;

  @override
  void initState() {
    super.initState();
    final expense = _expense;
    _store = TextEditingController(text: expense?.store ?? '');
    _note = TextEditingController(text: expense?.note ?? '');
    _link = TextEditingController(text: expense?.link ?? '');
    _amount = TextEditingController(
      text: expense == null ? '' : toInputAmount(expense.amount),
    );
    final now = DateTime.now();
    _date = expense?.date ?? DateTime(now.year, now.month, now.day);
    _categoryId = expense?.category;
    _subcategoryId = expense?.subcategory;
    _personId = expense?.person;
    _debtRows = [
      for (final debt in expense?.openDebts ?? const <ExpenseDebt>[])
        DebtRowState.fromDebt(debt),
    ];
    _hasDebts = _debtRows.isNotEmpty;
    _log.fine(
      _isEdit ? 'Editez cheltuiala ${expense!.id}' : 'Adaug o cheltuială',
    );
  }

  @override
  void dispose() {
    _store.dispose();
    _note.dispose();
    _link.dispose();
    _amount.dispose();
    for (final row in _debtRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _toggleDebts(bool value) {
    _log.fine('Datorii ${value ? 'activate' : 'dezactivate'}');
    setState(() {
      _hasDebts = value;
      _error = null;
      // Ca pe web: bifarea pornește cu un rând gol.
      if (value && _debtRows.isEmpty) _debtRows.add(DebtRowState());
    });
  }

  void _addDebtRow() {
    _log.fine('Rând de datorie adăugat');
    setState(() {
      _debtRows.add(DebtRowState());
      _error = null;
    });
  }

  void _removeDebtRow(DebtRowState row) {
    _log.fine('Rând de datorie șters');
    setState(() {
      _debtRows.remove(row);
      _error = null;
    });
    row.dispose();
  }

  void _clearServerError() {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _pickDate() async {
    final picked = await pickFormDate(context, _date);
    if (picked != null && mounted) {
      setState(() {
        _date = picked;
        _error = null;
      });
    }
  }

  Future<void> _save() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;

    final input = ExpenseInput(
      date: _date,
      amount: parseAmountInput(_amount.text)!,
      store: _store.text.trim(),
      person: _personId!,
      category: _categoryId!,
      subcategory: _subcategoryId!,
      note: _note.text.trim(),
      link: _link.text.trim(),
      // Lista completă a datoriilor deschise; bifa debifată le șterge (ca pe web).
      debts: _hasDebts ? [for (final row in _debtRows) row.toInput()] : [],
    );

    _log.info(
      _isEdit
          ? 'Salvez cheltuiala ${_expense!.id}'
          : 'Salvez o cheltuială nouă',
    );
    await _run(
      () => ref.read(expenseActionsProvider).save(input, id: _expense?.id),
      _isEdit ? 'Cheltuiala a fost salvată.' : 'Cheltuiala a fost adăugată.',
    );
  }

  Future<void> _delete() async {
    final expense = _expense!;
    final confirmed = await confirmDelete(
      context,
      title: 'Șterge cheltuiala',
      message:
          'Ștergi cheltuiala de ${formatAmount(expense.amount)} din '
          '${formatShortDate(expense.date)} (${expense.categoryName} / '
          '${expense.subcategoryName}). Acțiunea nu poate fi anulată.',
    );
    if (!confirmed || !mounted) return;

    _log.info('Șterg cheltuiala ${expense.id}');
    await _run(
      () => ref.read(expenseActionsProvider).delete(expense),
      'Cheltuiala a fost ștearsă.',
    );
  }

  /// Rulează o acțiune pe server: încărcare, apoi mesaj + înapoi, sau eroarea în formular.
  Future<void> _run(Future<void> Function() action, String successText) async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    // Capturat înainte de `await`: mesajul apare pe ecranul de dedesubt, după `pop`.
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(successText)));
      context.pop();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final members = ref.watch(membersProvider);
    final userId = ref.watch(authControllerProvider).value?.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Editează cheltuiala' : 'Adaugă cheltuială'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Șterge',
              onPressed: _submitting ? null : _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: switch ((categories, members)) {
          (AsyncData(value: final cats), AsyncData(value: final people)) =>
            _buildForm(cats, people, userId),
          (AsyncError(:final error), _) ||
          (_, AsyncError(:final error)) => ErrorView(
            message: error is ApiException
                ? error.message
                : 'A apărut o eroare neașteptată.',
            onRetry: () {
              _log.fine('Reîncerc listele formularului');
              ref
                ..invalidate(categoriesProvider)
                ..invalidate(membersProvider);
            },
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _buildForm(
    List<Category> categories,
    List<Member> members,
    String? userId,
  ) {
    final expense = _expense;
    final error = _error;
    final banner = bannerMessage(error, expenseFormFields);
    // Ca pe web: la o cheltuială nouă, persoana implicită e userul logat (doar dacă e membru;
    // altfel câmpul rămâne de ales).
    if (expense == null &&
        _personId == null &&
        members.any((m) => m.id == userId)) {
      _personId = userId;
    }

    // Ca pe web: elementele active, plus valoarea curentă a cheltuielii editate (chiar dacă
    // între timp a fost dezactivată).
    final categoryOptions = <ChoiceOption>[
      for (final category in categories)
        if (category.isActive || category.id == expense?.category)
          (id: category.id, name: category.name),
    ];
    final personOptions = <ChoiceOption>[
      for (final member in members) (id: member.id, name: member.username),
      if (expense != null && !members.any((m) => m.id == expense.person))
        (id: expense.person, name: expense.personName),
    ];

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (banner != null) ...[
            ErrorBanner(message: banner),
            const SizedBox(height: 16),
          ],
          DateField(
            date: _date,
            enabled: !_submitting,
            errorText: serverFieldError(error, 'date'),
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),
          ChoiceField(
            // Cheia se schimbă cu valoarea: câmpul se reconstruiește cu ea selectată.
            key: ValueKey('category-$_categoryId-${categoryOptions.length}'),
            label: 'Categorie',
            hint: 'Selectează categoria',
            value: _categoryId,
            options: categoryOptions,
            errorText: serverFieldError(error, 'category'),
            onChanged: _submitting
                ? null
                : (value) => setState(() {
                    if (value == _categoryId) return;
                    _categoryId = value;
                    // Subcategoria aparține categoriei: la schimbare se alege din nou.
                    _subcategoryId = null;
                    _error = null;
                  }),
          ),
          const SizedBox(height: 16),
          _subcategoryField(),
          const SizedBox(height: 16),
          ChoiceField(
            key: ValueKey('person-$_personId-${personOptions.length}'),
            label: 'Persoană',
            hint: 'Selectează persoana',
            value: _personId,
            options: personOptions,
            errorText: serverFieldError(error, 'person'),
            onChanged: _submitting
                ? null
                : (value) => setState(() {
                    _personId = value;
                    _error = null;
                  }),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _store,
            enabled: !_submitting,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Magazin',
              errorText: serverFieldError(error, 'store'),
            ),
            validator: validateRequiredText,
            onChanged: (_) => _clearServerError(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _note,
            enabled: !_submitting,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Notă (opțional)',
              errorText: serverFieldError(error, 'note'),
            ),
            onChanged: (_) => _clearServerError(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _link,
            enabled: !_submitting,
            keyboardType: TextInputType.url,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Link (opțional)',
              hintText: 'https://...',
              errorText: serverFieldError(error, 'link'),
              // Butonul apare doar când linkul e valid; `ListenableBuilder` îl redesenează
              // la fiecare literă scrisă, fără setState pe tot formularul.
              suffixIcon: ListenableBuilder(
                listenable: _link,
                builder: (context, _) {
                  final link = _link.text.trim();
                  if (link.isEmpty || validateLink(link) != null) {
                    return const SizedBox.shrink();
                  }
                  return IconButton(
                    tooltip: 'Deschide bonul',
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () => openExternalLink(context, link),
                  );
                },
              ),
            ),
            validator: validateLink,
            onChanged: (_) => _clearServerError(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _amount,
            enabled: !_submitting,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Sumă (lei)',
              hintText: '0,00',
              errorText: serverFieldError(error, 'amount'),
            ),
            validator: validateAmount,
            onChanged: (_) => _clearServerError(),
            onFieldSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 8),
          DebtRowsSection(
            enabled: !_submitting,
            hasDebts: _hasDebts,
            rows: _debtRows,
            // Plătitorul nu își poate datora sieși.
            memberOptions: [
              for (final option in personOptions)
                if (option.id != _personId) option,
            ],
            errors: parseDebtErrors(error),
            onToggle: _toggleDebts,
            onAdd: _addDebtRow,
            onRemove: _removeDebtRow,
            onChanged: () => setState(() => _error = null),
          ),
          const SizedBox(height: 24),
          SaveButton(busy: _submitting, onPressed: _save),
        ],
      ),
    );
  }

  Widget _subcategoryField() {
    final categoryId = _categoryId;
    if (categoryId == null) {
      return const ChoiceField(
        label: 'Subcategorie',
        hint: 'Selectează întâi categoria',
        value: null,
        options: [],
        onChanged: null,
      );
    }

    final subcategories = ref.watch(subcategoriesProvider(categoryId));
    return subcategories.when(
      data: (items) => ChoiceField(
        // Cheia include categoria: la schimbarea ei câmpul se reconstruiește, gol.
        key: ValueKey('subcategory-$categoryId'),
        label: 'Subcategorie',
        hint: 'Selectează subcategoria',
        value: _subcategoryId,
        options: [
          for (final item in items)
            if (item.isActive || item.id == _expense?.subcategory)
              (id: item.id, name: item.name),
        ],
        errorText: serverFieldError(_error, 'subcategory'),
        onChanged: _submitting
            ? null
            : (value) => setState(() {
                _subcategoryId = value;
                _error = null;
              }),
      ),
      error: (error, _) => ChoiceField(
        label: 'Subcategorie',
        hint: 'Subcategoriile nu au putut fi încărcate',
        value: null,
        options: const [],
        errorText: error is ApiException ? error.message : null,
        onChanged: null,
      ),
      loading: () => const ChoiceField(
        label: 'Subcategorie',
        hint: 'Se încarcă...',
        value: null,
        options: [],
        onChanged: null,
      ),
    );
  }
}
