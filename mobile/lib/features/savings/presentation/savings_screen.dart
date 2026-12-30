import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';
import '../../../core/format/months.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/status_views.dart';
import '../../../routes.dart';
import '../application/savings_providers.dart';
import '../data/savings_entry.dart';

final _log = Logger('SavingsScreen');

/// „Economii” (doar admin): soldul, totalurile și toate operațiunile.
class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savings = ref.watch(savingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Economii')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Adaugă operațiune',
        onPressed: () => context.push(Routes.savingsEntryNew),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: savings.when(
          data: (overview) {
            _log.fine('Afișez ${overview.entries.length} operațiuni');
            return RefreshIndicator(
              onRefresh: () {
                _log.fine('Reîncărcare manuală a economiilor');
                return ref.refresh(savingsProvider.future);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  _BalanceCard(overview: overview),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'Operațiuni',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  if (overview.entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        'Nu există încă nicio operațiune.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  else
                    DayCard(
                      rows: [
                        for (final entry in overview.entries)
                          _EntryRow(entry: entry),
                      ],
                    ),
                ],
              ),
            );
          },
          error: (error, _) => ErrorView(
            message: error is ApiException
                ? error.message
                : 'A apărut o eroare neașteptată.',
            onRetry: () => ref.invalidate(savingsProvider),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.overview});

  final SavingsOverview overview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sold economii',
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              formatAmount(overview.balance),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              // Ca pe web: retragerile fără semn.
              'Depuneri ${formatAmount(overview.deposits)} · '
              'Retrageri ${formatAmount(absoluteApiAmount(overview.withdrawals))}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final SavingsEntry entry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final withdrawal = entry.isWithdrawal;
    return InkWell(
      onTap: () {
        _log.fine('Deschid operațiunea ${entry.id}');
        context.push(Routes.savingsEntryEdit, extra: entry);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    withdrawal ? 'Retragere' : 'Depunere',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatShortDate(entry.date)} · ${entry.personName}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  if (entry.note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      entry.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.inkSoft,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${withdrawal ? '−' : '+'}${formatAmount(entry.absoluteAmount)}',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: withdrawal ? AppColors.danger : AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
