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
import '../application/savings_providers.dart';
import '../data/savings_entry.dart';
import 'savings_form_logic.dart';

final _log = Logger('SavingsEntryFormScreen');

/// „Operațiune nouă” (fără [entry]) sau „Editează operațiunea”, cu ștergere la editare.
class SavingsEntryFormScreen extends ConsumerStatefulWidget {
  const SavingsEntryFormScreen({super.key, this.entry});

  final SavingsEntry? entry;

  @override
  ConsumerState<SavingsEntryFormScreen> createState() =>
      _SavingsEntryFormScreenState();
}

class _SavingsEntryFormScreenState
    extends ConsumerState<SavingsEntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _note;

  late SavingsKind _kind;
  late DateTime _date;
  String? _personId;

  bool _submitting = false;
  ApiException? _error;

  SavingsEntry? get _entry => widget.entry;
  bool get _isEdit => _entry != null;

  @override
  void initState() {
    super.initState();
    final entry = _entry;
    // La editare, tipul pornește din semnul sumei, iar suma se arată fără semn.
    _kind = entry?.kind ?? SavingsKind.deposit;
    _amount = TextEditingController(
      text: entry == null ? '' : toInputAmount(entry.absoluteAmount),
    );
    _note = TextEditingController(text: entry?.note ?? '');
    final now = DateTime.now();
    _date = entry?.date ?? DateTime(now.year, now.month, now.day);
    _personId = entry?.person;
    _log.fine(
      _isEdit ? 'Editez operațiunea ${entry!.id}' : 'Adaug o operațiune',
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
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

    final input = SavingsEntryInput(
      date: _date,
      kind: _kind,
      amount: parseAmountInput(_amount.text)!,
      person: _personId!,
      note: _note.text.trim(),
    );
    _log.info(
      _isEdit
          ? 'Salvez operațiunea ${_entry!.id}'
          : 'Salvez o operațiune nouă (${_kind.name})',
    );
    await _run(
      () => ref.read(savingsActionsProvider).save(input, id: _entry?.id),
      _isEdit ? 'Operațiunea a fost salvată.' : 'Operațiunea a fost adăugată.',
    );
  }

  Future<void> _delete() async {
    final entry = _entry!;
    final kindLabel = entry.isWithdrawal ? 'retragerea' : 'depunerea';
    final confirmed = await confirmDelete(
      context,
      title: 'Șterge operațiunea',
      message:
          'Ștergi $kindLabel de ${formatAmount(entry.absoluteAmount)} din '
          '${formatShortDate(entry.date)}. Acțiunea nu poate fi anulată.',
    );
    if (!confirmed || !mounted) return;

    _log.info('Șterg operațiunea ${entry.id}');
    await _run(
      () => ref.read(savingsActionsProvider).delete(entry),
      'Operațiunea a fost ștearsă.',
    );
  }

  Future<void> _run(Future<void> Function() action, String successText) async {
    setState(() {
      _submitting = true;
      _error = null;
    });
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
    final members = ref.watch(membersProvider);
    final userId = ref.watch(authControllerProvider).value?.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Editează operațiunea' : 'Operațiune nouă'),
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
        child: members.when(
          data: (people) => _buildForm(people, userId),
          error: (error, _) => ErrorView(
            message: error is ApiException
                ? error.message
                : 'A apărut o eroare neașteptată.',
            onRetry: () => ref.invalidate(membersProvider),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  Widget _buildForm(List<Member> members, String? userId) {
    final entry = _entry;
    final error = _error;
    final banner = bannerMessage(error, savingsFormFields);
    if (entry == null &&
        _personId == null &&
        members.any((m) => m.id == userId)) {
      _personId = userId;
    }
    final personOptions = <ChoiceOption>[
      for (final member in members) (id: member.id, name: member.username),
      if (entry != null && !members.any((m) => m.id == entry.person))
        (id: entry.person, name: entry.personName),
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
          SegmentedButton<SavingsKind>(
            segments: const [
              ButtonSegment(
                value: SavingsKind.deposit,
                label: Text('Depunere'),
                icon: Icon(Icons.south_west),
              ),
              ButtonSegment(
                value: SavingsKind.withdrawal,
                label: Text('Retragere'),
                icon: Icon(Icons.north_east),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: _submitting
                ? null
                : (selection) => setState(() {
                    _kind = selection.first;
                    _error = null;
                    _log.fine('Tip ales: ${_kind.name}');
                  }),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _amount,
            enabled: !_submitting,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Sumă (lei)',
              hintText: '0,00',
              errorText: serverFieldError(error, 'amount'),
            ),
            validator: validateAmount,
            onChanged: (_) => _clearServerError(),
          ),
          const SizedBox(height: 16),
          DateField(
            date: _date,
            enabled: !_submitting,
            errorText: serverFieldError(error, 'date'),
            onTap: _pickDate,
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
            decoration: InputDecoration(
              labelText: 'Notă (opțional)',
              errorText: serverFieldError(error, 'note'),
            ),
            onChanged: (_) => _clearServerError(),
          ),
          const SizedBox(height: 24),
          SaveButton(busy: _submitting, onPressed: _save),
        ],
      ),
    );
  }
}
