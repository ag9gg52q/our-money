import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';
import '../../../core/format/months.dart';
import '../../../core/open_link.dart';
import '../../../core/theme.dart';
import '../../auth/application/auth_controller.dart';
import '../../lookups/application/lookups_providers.dart';
import '../../lookups/data/lookups.dart';
import '../application/expenses_providers.dart';
import '../data/expense.dart';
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
    super.dispose();
  }

  void _clearServerError() {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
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
    );

    _log.info(
      _isEdit
          ? 'Salvez cheltuiala ${_expense!.id}'
          : 'Salvez o cheltuială nouă',
    );
    setState(() {
      _submitting = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(expenseActionsProvider).save(input, id: _expense?.id);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Cheltuiala a fost salvată.'
                : 'Cheltuiala a fost adăugată.',
          ),
        ),
      );
      context.pop();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _confirmDelete() async {
    final expense = _expense!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Șterge cheltuiala'),
        content: Text(
          'Ștergi cheltuiala de ${formatAmount(expense.amount)} din '
          '${formatShortDate(expense.date)} (${expense.categoryName} / '
          '${expense.subcategoryName}). Acțiunea nu poate fi anulată.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Anulează'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Șterge'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    _log.info('Șterg cheltuiala ${expense.id}');
    setState(() {
      _submitting = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(expenseActionsProvider).delete(expense);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Cheltuiala a fost ștearsă.')),
      );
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
              onPressed: _submitting ? null : _confirmDelete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: switch ((categories, members)) {
          (AsyncData(value: final cats), AsyncData(value: final people)) =>
            _buildForm(cats, people, userId),
          (AsyncError(:final error), _) ||
          (_, AsyncError(:final error)) => _LookupError(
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
    // Ca pe web: la o cheltuială nouă, persoana implicită e userul logat (doar dacă e membru;
    // altfel câmpul rămâne de ales).
    if (expense == null &&
        _personId == null &&
        members.any((m) => m.id == userId)) {
      _personId = userId;
    }
    final error = _error;
    final banner = bannerMessage(error);

    // Ca pe web: elementele active, plus valoarea curentă a cheltuielii editate (chiar dacă
    // între timp a fost dezactivată).
    final categoryOptions = [
      for (final category in categories)
        if (category.isActive || category.id == expense?.category)
          (id: category.id, name: category.name),
    ];
    final personOptions = [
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
            _ErrorBanner(message: banner),
            const SizedBox(height: 16),
          ],
          if (expense != null && expense.hasOpenDebts) ...[
            const _InfoNote(
              message: 'Datoriile acestei cheltuieli se gestionează pe site.',
            ),
            const SizedBox(height: 16),
          ],
          _DateField(
            date: _date,
            enabled: !_submitting,
            errorText: serverFieldError(error, 'date'),
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),
          _choiceField(
            label: 'Categorie',
            hint: 'Selectează categoria',
            value: _categoryId,
            options: categoryOptions,
            errorText: serverFieldError(error, 'category'),
            onChanged: (value) => setState(() {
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
          _choiceField(
            label: 'Persoană',
            hint: 'Selectează persoana',
            value: _personId,
            options: personOptions,
            errorText: serverFieldError(error, 'person'),
            onChanged: (value) => setState(() {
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
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _save,
            child: _submitting
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.surface,
                    ),
                  )
                : const Text('Salvează'),
          ),
        ],
      ),
    );
  }

  Widget _subcategoryField() {
    final categoryId = _categoryId;
    if (categoryId == null) {
      return _choiceField(
        label: 'Subcategorie',
        hint: 'Selectează întâi categoria',
        value: null,
        options: const [],
        onChanged: null,
      );
    }

    final subcategories = ref.watch(subcategoriesProvider(categoryId));
    return subcategories.when(
      data: (items) => _choiceField(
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
        onChanged: (value) => setState(() {
          _subcategoryId = value;
          _error = null;
        }),
      ),
      error: (error, _) => _choiceField(
        label: 'Subcategorie',
        hint: 'Subcategoriile nu au putut fi încărcate',
        value: null,
        options: const [],
        errorText: error is ApiException ? error.message : null,
        onChanged: null,
      ),
      loading: () => _choiceField(
        label: 'Subcategorie',
        hint: 'Se încarcă...',
        value: null,
        options: const [],
        onChanged: null,
      ),
    );
  }

  Widget _choiceField({
    Key? key,
    required String label,
    required String hint,
    required String? value,
    required List<({String id, String name})> options,
    required ValueChanged<String?>? onChanged,
    String? errorText,
  }) {
    // O valoare care nu mai e printre opțiuni ar face dropdown-ul să arunce o eroare.
    final selected = options.any((o) => o.id == value) ? value : null;
    return DropdownButtonFormField<String>(
      key: key ?? ValueKey('$label-$selected-${options.length}'),
      initialValue: selected,
      isExpanded: true,
      hint: Text(hint),
      decoration: InputDecoration(labelText: label, errorText: errorText),
      items: [
        for (final option in options)
          DropdownMenuItem(
            value: option.id,
            child: Text(option.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: _submitting ? null : onChanged,
      validator: validateRequiredChoice,
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.date,
    required this.enabled,
    required this.onTap,
    this.errorText,
  });

  final DateTime date;
  final bool enabled;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(appRadius),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Data',
          errorText: errorText,
          enabled: enabled,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(formatShortDate(date)),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(appRadius),
      ),
      child: Text(message, style: const TextStyle(color: AppColors.danger)),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warmSoft,
        borderRadius: BorderRadius.circular(appRadius),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.warm),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: const TextStyle(color: AppColors.warm)),
          ),
        ],
      ),
    );
  }
}

class _LookupError extends StatelessWidget {
  const _LookupError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.muted),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
              onPressed: onRetry,
              child: const Text('Reîncearcă'),
            ),
          ],
        ),
      ),
    );
  }
}
