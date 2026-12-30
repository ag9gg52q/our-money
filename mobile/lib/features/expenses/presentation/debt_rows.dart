import 'package:material_ui/material_ui.dart';

import '../../../core/format/money.dart';
import '../../../core/forms/validators.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/form_parts.dart';
import '../data/expense.dart';
import 'debt_errors.dart';

/// Valoarea din „Cine datorează” pentru o persoană din afara gospodăriei.
const otherDebtor = 'other';

/// Starea unui rând de datorie din formular. Ține controlerele câmpurilor de text, deci
/// trebuie închis cu [dispose] când rândul dispare sau formularul se închide.
class DebtRowState {
  DebtRowState({this.id, this.debtor, String name = '', String amount = ''})
    : name = TextEditingController(text: name),
      amount = TextEditingController(text: amount);

  /// Rândul pornit dintr-o datorie deschisă existentă (își păstrează `id`-ul la salvare).
  factory DebtRowState.fromDebt(ExpenseDebt debt) => DebtRowState(
    id: debt.id,
    debtor: debt.debtor ?? otherDebtor,
    name: debt.debtorName,
    amount: toInputAmount(debt.amount),
  );

  /// Cheie stabilă pentru widget, chiar dacă rândurile de deasupra se șterg.
  final UniqueKey key = UniqueKey();
  final String? id;

  /// Id-ul membrului, [otherDebtor] sau `null` (încă neales).
  String? debtor;
  final TextEditingController name;
  final TextEditingController amount;

  bool get isOther => debtor == otherDebtor;

  /// Datoria de trimis la API; apelată doar după validarea formularului.
  DebtInput toInput() => DebtInput(
    id: id,
    debtor: isOther ? null : debtor,
    debtorName: isOther ? name.text.trim() : '',
    amount: parseAmountInput(amount.text)!,
  );

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

/// Secțiunea de datorii: bifa „Alții îmi datorează o parte”, rândurile și eroarea pe listă.
class DebtRowsSection extends StatelessWidget {
  const DebtRowsSection({
    super.key,
    required this.enabled,
    required this.hasDebts,
    required this.rows,
    required this.memberOptions,
    required this.errors,
    required this.onToggle,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
  });

  final bool enabled;
  final bool hasDebts;
  final List<DebtRowState> rows;

  /// Membrii care pot datora (fără plătitor); „Altcineva” se adaugă aici.
  final List<ChoiceOption> memberOptions;
  final DebtErrors errors;
  final ValueChanged<bool> onToggle;
  final VoidCallback onAdd;
  final ValueChanged<DebtRowState> onRemove;

  /// Apelat la orice schimbare într-un rând, ca formularul să se redeseneze.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final options = [...memberOptions, (id: otherDebtor, name: 'Altcineva')];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          value: hasDebts,
          onChanged: enabled ? (value) => onToggle(value ?? false) : null,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Alții îmi datorează o parte'),
          subtitle: const Text(
            'Partea lor rămâne în cheltuială până o întorc.',
          ),
        ),
        if (hasDebts) ...[
          for (var index = 0; index < rows.length; index++) ...[
            _DebtRowCard(
              key: rows[index].key,
              row: rows[index],
              options: options,
              errors: errors.rows[index] ?? const {},
              enabled: enabled,
              onRemove: () => onRemove(rows[index]),
              onChanged: onChanged,
            ),
            const SizedBox(height: 12),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: enabled ? onAdd : null,
              icon: const Icon(Icons.add),
              label: const Text('Adaugă persoană'),
            ),
          ),
        ],
        if (errors.list != null) ...[
          const SizedBox(height: 4),
          Text(
            errors.list!,
            style: textTheme.bodySmall?.copyWith(color: AppColors.danger),
          ),
        ],
      ],
    );
  }
}

class _DebtRowCard extends StatelessWidget {
  const _DebtRowCard({
    super.key,
    required this.row,
    required this.options,
    required this.errors,
    required this.enabled,
    required this.onRemove,
    required this.onChanged,
  });

  final DebtRowState row;
  final List<ChoiceOption> options;
  final Map<String, String> errors;
  final bool enabled;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      decoration: BoxDecoration(
        color: AppColors.ground,
        borderRadius: BorderRadius.circular(appRadius),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                ChoiceField(
                  key: ValueKey(
                    'debtor-${row.key}-${row.debtor}-${options.length}',
                  ),
                  label: 'Cine datorează',
                  hint: 'Alege persoana',
                  value: row.debtor,
                  options: options,
                  errorText: errors['debtor'],
                  onChanged: enabled
                      ? (value) {
                          row.debtor = value;
                          onChanged();
                        }
                      : null,
                ),
                if (row.isOther) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: row.name,
                    enabled: enabled,
                    maxLength: 100,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nume',
                      counterText: '',
                      errorText: errors['debtor_name'],
                    ),
                    validator: validateRequiredText,
                    onChanged: (_) => onChanged(),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: row.amount,
                  enabled: enabled,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Sumă (lei)',
                    hintText: '0,00',
                    errorText: errors['amount'],
                  ),
                  validator: validateAmount,
                  onChanged: (_) => onChanged(),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Șterge persoana',
            onPressed: enabled ? onRemove : null,
            icon: const Icon(Icons.close, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
