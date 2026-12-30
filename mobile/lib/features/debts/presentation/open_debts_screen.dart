import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';
import '../../../core/format/months.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/form_parts.dart';
import '../../../core/widgets/status_views.dart';
import '../application/debts_providers.dart';
import '../data/open_debt.dart';
import 'settle_debt_sheet.dart';

final _log = Logger('OpenDebtsScreen');

/// „Datorii deschise”: cine îi datorează cui, cu întoarcerea și anularea fiecărei datorii.
class OpenDebtsScreen extends ConsumerWidget {
  const OpenDebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debts = ref.watch(openDebtsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Datorii deschise')),
      body: SafeArea(
        child: debts.when(
          data: (items) {
            _log.fine('Afișez ${items.length} datorii deschise');
            return RefreshIndicator(
              onRefresh: () {
                _log.fine('Reîncărcare manuală a datoriilor');
                return ref.refresh(openDebtsProvider.future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: items.isEmpty
                    ? [const _NoDebts()]
                    : [
                        for (final debt in items) ...[
                          _DebtCard(debt: debt),
                          const SizedBox(height: 12),
                        ],
                      ],
              ),
            );
          },
          error: (error, _) => ErrorView(
            message: error is ApiException
                ? error.message
                : 'A apărut o eroare neașteptată.',
            onRetry: () => ref.invalidate(openDebtsProvider),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}

class _NoDebts extends StatelessWidget {
  const _NoDebts();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 48,
            color: AppColors.muted,
          ),
          const SizedBox(height: 12),
          Text(
            'Nimeni nu datorează nimic.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _DebtCard extends ConsumerWidget {
  const _DebtCard({required this.debt});

  final OpenDebt debt;

  Future<void> _settle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final settled = await showSettleDebtSheet(context, debt);
    if (settled) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Datoria a fost marcată ca întoarsă.')),
      );
    }
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmAction(
      context,
      title: 'Anulează datoria',
      message:
          '${debt.debtorLabel} nu mai datorează ${formatAmount(debt.amount)}. '
          'Cheltuiala lui ${debt.payerName} rămâne neschimbată.',
      confirmLabel: 'Anulează datoria',
      cancelLabel: 'Renunță',
      destructive: true,
    );
    if (!confirmed) return;

    _log.info('Anulez datoria ${debt.id}');
    try {
      await ref.read(debtActionsProvider).cancel(debt);
      messenger.showSnackBar(
        const SnackBar(content: Text('Datoria a fost anulată.')),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final meta = [
      formatShortDate(debt.expenseDate),
      if (debt.expenseStore.isNotEmpty) debt.expenseStore,
      'din ${formatAmount(debt.expenseAmount)}',
    ].join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: debt.debtorLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: ' îi datorează lui ${debt.payerName}',
                              style: const TextStyle(color: AppColors.inkSoft),
                            ),
                          ],
                        ),
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meta,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    formatAmount(debt.amount),
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Anulează datoria',
                  onPressed: () => _cancel(context, ref),
                  icon: const Icon(Icons.close, color: AppColors.muted),
                ),
                const SizedBox(width: 4),
                OutlinedButton(
                  onPressed: () => _settle(context),
                  child: const Text('Întoarce'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
