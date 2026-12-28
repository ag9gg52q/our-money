import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';
import '../../../core/format/months.dart';
import '../../../core/forms/validators.dart';
import '../../../core/widgets/form_parts.dart';
import '../../../core/widgets/status_views.dart';
import '../../auth/application/auth_controller.dart';
import '../../lookups/application/lookups_providers.dart';
import '../../lookups/data/lookups.dart';
import '../application/incomes_providers.dart';
import '../data/income.dart';
import 'income_form_logic.dart';

final _log = Logger('IncomeFormScreen');

/// Adăugarea (fără [income]) sau editarea unui venit, cu ștergere în modul editare.
class IncomeFormScreen extends ConsumerStatefulWidget {
  const IncomeFormScreen({super.key, this.income});

  final Income? income;

  @override
  ConsumerState<IncomeFormScreen> createState() => _IncomeFormScreenState();
}

class _IncomeFormScreenState extends ConsumerState<IncomeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _note;
  late final TextEditingController _amount;

  late DateTime _date;
  String? _sourceId;
  String? _personId;

  bool _submitting = false;
  ApiException? _error;

  Income? get _income => widget.income;
  bool get _isEdit => _income != null;

  @override
  void initState() {
    super.initState();
    final income = _income;
    _note = TextEditingController(text: income?.note ?? '');
    _amount = TextEditingController(
      text: income == null ? '' : toInputAmount(income.amount),
    );
    final now = DateTime.now();
    _date = income?.date ?? DateTime(now.year, now.month, now.day);
    _sourceId = income?.incomeSource;
    _personId = income?.person;
    _log.fine(_isEdit ? 'Editez venitul ${income!.id}' : 'Adaug un venit');
  }

  @override
  void dispose() {
    _note.dispose();
    _amount.dispose();
    super.dispose();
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

    final input = IncomeInput(
      date: _date,
      amount: parseAmountInput(_amount.text)!,
      person: _personId!,
      incomeSource: _sourceId!,
      note: _note.text.trim(),
    );

    _log.info(
      _isEdit ? 'Salvez venitul ${_income!.id}' : 'Salvez un venit nou',
    );
    await _run(
      () => ref.read(incomeActionsProvider).save(input, id: _income?.id),
      _isEdit ? 'Venitul a fost salvat.' : 'Venitul a fost adăugat.',
    );
  }

  Future<void> _delete() async {
    final income = _income!;
    final confirmed = await confirmDelete(
      context,
      title: 'Șterge venitul',
      message:
          'Ștergi venitul de ${formatAmount(income.amount)} din '
          '${formatShortDate(income.date)} (${income.incomeSourceName}). '
          'Acțiunea nu poate fi anulată.',
    );
    if (!confirmed || !mounted) return;

    _log.info('Șterg venitul ${income.id}');
    await _run(
      () => ref.read(incomeActionsProvider).delete(income),
      'Venitul a fost șters.',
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
    final sources = ref.watch(incomeSourcesProvider);
    final members = ref.watch(membersProvider);
    final userId = ref.watch(authControllerProvider).value?.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Editează venitul' : 'Adaugă venit'),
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
        child: switch ((sources, members)) {
          (AsyncData(value: final items), AsyncData(value: final people)) =>
            _buildForm(items, people, userId),
          (AsyncError(:final error), _) ||
          (_, AsyncError(:final error)) => ErrorView(
            message: error is ApiException
                ? error.message
                : 'A apărut o eroare neașteptată.',
            onRetry: () {
              _log.fine('Reîncerc listele formularului');
              ref
                ..invalidate(incomeSourcesProvider)
                ..invalidate(membersProvider);
            },
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _buildForm(
    List<IncomeSource> sources,
    List<Member> members,
    String? userId,
  ) {
    final income = _income;
    final error = _error;
    final banner = bannerMessage(error, incomeFormFields);
    // Ca pe web: la un venit nou, persoana implicită e userul logat (dacă e membru).
    if (income == null &&
        _personId == null &&
        members.any((m) => m.id == userId)) {
      _personId = userId;
    }

    // Sursele active, plus sursa curentă a venitului editat (chiar dacă e dezactivată).
    final sourceOptions = <ChoiceOption>[
      for (final source in sources)
        if (source.isActive || source.id == income?.incomeSource)
          (id: source.id, name: source.name),
    ];
    final personOptions = <ChoiceOption>[
      for (final member in members) (id: member.id, name: member.username),
      if (income != null && !members.any((m) => m.id == income.person))
        (id: income.person, name: income.personName),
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
            key: ValueKey('source-$_sourceId-${sourceOptions.length}'),
            label: 'Sursă de venit',
            hint: 'Selectează sursa',
            value: _sourceId,
            options: sourceOptions,
            errorText: serverFieldError(error, 'income_source'),
            onChanged: _submitting
                ? null
                : (value) => setState(() {
                    _sourceId = value;
                    _error = null;
                  }),
          ),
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
          SaveButton(busy: _submitting, onPressed: _save),
        ],
      ),
    );
  }
}
