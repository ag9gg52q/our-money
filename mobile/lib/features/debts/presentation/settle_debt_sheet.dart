import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';
import '../../../core/forms/validators.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/form_parts.dart';
import '../application/debts_providers.dart';
import '../data/open_debt.dart';

final _log = Logger('SettleDebtSheet');

const _settleFormFields = {'amount', 'date'};

/// Validarea sumei întoarse: o sumă validă, cel mult cât datoria (comparată în bani întregi).
String? validateSettleAmount(String? value, String debtAmount) {
  final basic = validateAmount(value);
  if (basic != null) return basic;
  final cents = amountToCents(parseAmountInput(value!)!);
  if (cents > amountToCents(debtAmount)) {
    return 'Suma întoarsă nu poate depăși datoria '
        '(${formatAmount(debtAmount)}).';
  }
  return null;
}

/// Deschide foaia „Datorie întoarsă”; întoarce `true` dacă datoria a fost întoarsă.
Future<bool> showSettleDebtSheet(BuildContext context, OpenDebt debt) async {
  final settled = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SettleDebtSheet(debt: debt),
  );
  return settled ?? false;
}

class SettleDebtSheet extends ConsumerStatefulWidget {
  const SettleDebtSheet({super.key, required this.debt});

  final OpenDebt debt;

  @override
  ConsumerState<SettleDebtSheet> createState() => _SettleDebtSheetState();
}

class _SettleDebtSheetState extends ConsumerState<SettleDebtSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late DateTime _date;
  bool _submitting = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    // Ca pe web: implicit toată datoria, la data de azi.
    _amount = TextEditingController(text: toInputAmount(widget.debt.amount));
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day);
    _log.fine('Întoarcere pentru datoria ${widget.debt.id}');
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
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

  Future<void> _confirm() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;

    _log.info('Confirm întoarcerea datoriei ${widget.debt.id}');
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(debtActionsProvider)
          .settle(
            widget.debt,
            amount: parseAmountInput(_amount.text)!,
            date: _date,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final debt = widget.debt;
    final textTheme = Theme.of(context).textTheme;
    final banner = bannerMessage(_error, _settleFormFields);

    return Padding(
      // Foaia urcă deasupra tastaturii.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Datorie întoarsă',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              if (banner != null) ...[
                ErrorBanner(message: banner),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _amount,
                enabled: !_submitting,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Suma întoarsă (lei)',
                  hintText: '0,00',
                  errorText: serverFieldError(_error, 'amount'),
                ),
                validator: (value) => validateSettleAmount(value, debt.amount),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              const SizedBox(height: 16),
              DateField(
                label: 'Data întoarcerii',
                date: _date,
                enabled: !_submitting,
                errorText: serverFieldError(_error, 'date'),
                onTap: _pickDate,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: const Text('Renunță'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submitting ? null : _confirm,
                      child: _submitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.surface,
                              ),
                            )
                          : const Text('Confirmă'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
