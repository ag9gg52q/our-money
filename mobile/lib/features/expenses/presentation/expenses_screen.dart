import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';
import '../../../core/format/months.dart';
import '../../../core/open_link.dart';
import '../../../core/state/selected_month.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/month_header.dart';
import '../../../core/widgets/status_views.dart';
import '../../../core/widgets/total_card.dart';
import '../../../routes.dart';
import '../application/expenses_providers.dart';
import '../data/expense.dart';

final _log = Logger('ExpensesScreen');

/// Tab-ul Cheltuieli: luna aleasă, totalul ei și cheltuielile grupate pe zile.
class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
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
            const MonthHeader(),
            Expanded(
              child: expenses.when(
                data: (list) {
                  _log.fine('Afișez $month: ${list.count} cheltuieli');
                  return _ExpenseListView(month: month, list: list);
                },
                error: (error, _) => ErrorView(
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

class _ExpenseListView extends ConsumerWidget {
  const _ExpenseListView({required this.month, required this.list});

  final YearMonth month;
  final ExpenseList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = <Widget>[
      _OpenDebtsButton(count: list.openDebtsCount),
      const SizedBox(height: 12),
      TotalCard(
        label: 'Total cheltuieli',
        total: list.total,
        countText: formatExpenseCount(list.count),
      ),
      const SizedBox(height: 16),
    ];

    if (list.expenses.isEmpty) {
      children.add(
        EmptyView(
          icon: Icons.receipt_long_outlined,
          message: 'Nicio cheltuială în luna aceasta.',
          actionLabel: 'Adaugă cheltuială',
          onAction: () => context.push(Routes.expenseNew),
        ),
      );
    } else {
      for (final day in groupByDay(list.expenses, (e) => e.date)) {
        children
          ..add(DayHeader(text: formatDayHeader(day.first.date)))
          ..add(DayCard(rows: [for (final e in day) _ExpenseRow(expense: e)]))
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

/// Butonul „Datorii deschise” cu numărul lor din toată gospodăria (insignă doar când > 0).
class _OpenDebtsButton extends StatelessWidget {
  const _OpenDebtsButton({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(44),
        backgroundColor: AppColors.surface,
      ),
      onPressed: () {
        _log.fine('Deschid datoriile deschise ($count)');
        context.push(Routes.debts);
      },
      icon: const Icon(Icons.people_outline),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Datorii deschise'),
          if (count > 0) ...[
            const SizedBox(width: 8),
            Badge(
              label: Text('$count'),
              backgroundColor: AppColors.warm,
              textColor: AppColors.surface,
            ),
          ],
        ],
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
