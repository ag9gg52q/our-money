import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';
import '../../../core/format/months.dart';
import '../../../core/open_link.dart';
import '../../../core/theme.dart';
import '../../../routes.dart';
import '../application/expenses_providers.dart';
import '../data/expense.dart';

final _log = Logger('ExpensesScreen');

/// Tab-ul Cheltuieli: luna aleasă, totalul ei și cheltuielile grupate pe zile.
class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedExpensesMonthProvider);
    final expenses = ref.watch(monthExpensesProvider(month));

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Adaugă cheltuială',
        onPressed: () => context.push(Routes.expenseNew),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _MonthHeader(month: month),
            Expanded(
              child: expenses.when(
                data: (list) {
                  _log.fine('Afișez $month: ${list.count} cheltuieli');
                  return _ExpenseListView(month: month, list: list);
                },
                error: (error, _) => _ErrorView(
                  message: error is ApiException
                      ? error.message
                      : 'A apărut o eroare neașteptată.',
                  onRetry: () {
                    _log.fine('Reîncerc lista pentru $month');
                    ref.invalidate(monthExpensesProvider(month));
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthHeader extends ConsumerWidget {
  const _MonthHeader({required this.month});

  final YearMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(selectedExpensesMonthProvider.notifier);
    final title = formatYearMonth(month);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Luna anterioară',
            onPressed: notifier.previous,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              // „decembrie 2026” → „Decembrie 2026” pentru titlu.
              '${title[0].toUpperCase()}${title.substring(1)}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            tooltip: 'Luna următoare',
            onPressed: notifier.next,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _ExpenseListView extends ConsumerWidget {
  const _ExpenseListView({required this.month, required this.list});

  final YearMonth month;
  final ExpenseList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = <Widget>[
      _TotalCard(list: list),
      const SizedBox(height: 16),
    ];

    if (list.expenses.isEmpty) {
      children.add(const _EmptyView());
    } else {
      // Lista vine sortată de server (cele mai noi primele): un grup nou la fiecare zi nouă.
      for (final day in _groupByDay(list.expenses)) {
        children
          ..add(_DayHeader(date: day.first.date))
          ..add(_DayCard(expenses: day))
          ..add(const SizedBox(height: 12));
      }
    }

    return RefreshIndicator(
      onRefresh: () {
        _log.fine('Reîncărcare manuală pentru $month');
        return ref.refresh(monthExpensesProvider(month).future);
      },
      child: ListView(
        // Permite tragerea în jos și când lista e scurtă.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: children,
      ),
    );
  }

  static List<List<Expense>> _groupByDay(List<Expense> expenses) {
    final days = <List<Expense>>[];
    for (final expense in expenses) {
      if (days.isEmpty || days.last.first.date != expense.date) {
        days.add([expense]);
      } else {
        days.last.add(expense);
      }
    }
    return days;
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.list});

  final ExpenseList list;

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
              'Total cheltuieli',
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              formatAmount(list.total),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              formatExpenseCount(list.count),
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final text = formatDayHeader(date);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
      child: Text(
        '${text[0].toUpperCase()}${text.substring(1)}',
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: AppColors.muted, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.expenses});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < expenses.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.line),
            _ExpenseRow(expense: expenses[i]),
          ],
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () {
        _log.fine('Deschid cheltuiala ${expense.id}');
        context.push(Routes.expenseEdit, extra: expense);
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
                    expense.store,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${expense.categoryName} / ${expense.subcategoryName} · '
                    '${expense.personName}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  if (expense.note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.notes,
                            size: 14,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            expense.note,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.inkSoft,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (expense.link.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _ReceiptChip(link: expense.link),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (expense.hasOpenDebts) ...[
              const Tooltip(
                message: 'Are datorii deschise',
                child: Icon(
                  Icons.people_outline,
                  size: 18,
                  color: AppColors.warm,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              formatAmount(expense.amount),
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eticheta „Bon”: deschide linkul bonului în browser (apăsarea pe restul rândului deschide
/// editarea).
class _ReceiptChip extends StatelessWidget {
  const _ReceiptChip({required this.link});

  final String link;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.infoSoft,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () {
          _log.fine('Deschid bonul');
          openExternalLink(context, link);
        },
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_outlined, size: 14, color: AppColors.info),
              SizedBox(width: 4),
              Text(
                'Bon',
                style: TextStyle(
                  color: AppColors.info,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: AppColors.muted,
          ),
          const SizedBox(height: 12),
          Text(
            'Nicio cheltuială în luna aceasta.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => context.push(Routes.expenseNew),
            icon: const Icon(Icons.add),
            label: const Text('Adaugă cheltuială'),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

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
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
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
