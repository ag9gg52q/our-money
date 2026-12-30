import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';
import '../../../core/format/months.dart';
import '../../../core/state/selected_month.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/month_header.dart';
import '../../../core/widgets/status_views.dart';
import '../../../core/widgets/total_card.dart';
import '../../../routes.dart';
import '../../auth/application/auth_controller.dart';
import '../application/incomes_providers.dart';
import '../data/income.dart';

final _log = Logger('IncomesScreen');

/// Tab-ul Venituri: luna comună, totalul ei și veniturile grupate pe zile.
class IncomesScreen extends ConsumerWidget {
  const IncomesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final incomes = ref.watch(monthIncomesProvider(month));

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Adaugă venit',
        onPressed: () => context.push(Routes.incomeNew),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const MonthHeader(),
            Expanded(
              child: incomes.when(
                data: (list) {
                  _log.fine('Afișez $month: ${list.count} venituri');
                  return _IncomeListView(month: month, list: list);
                },
                error: (error, _) => ErrorView(
                  message: error is ApiException
                      ? error.message
                      : 'A apărut o eroare neașteptată.',
                  onRetry: () {
                    _log.fine('Reîncerc lista pentru $month');
                    ref.invalidate(monthIncomesProvider(month));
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

class _IncomeListView extends ConsumerWidget {
  const _IncomeListView({required this.month, required this.list});

  final YearMonth month;
  final IncomeList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ca pe web: Economiile sunt doar pentru admin.
    final isAdmin = ref.watch(authControllerProvider).value?.isAdmin ?? false;
    final children = <Widget>[
      if (isAdmin) ...[const _SavingsButton(), const SizedBox(height: 12)],
      TotalCard(
        label: 'Total venituri',
        total: list.total,
        countText: formatIncomeCount(list.count),
      ),
      const SizedBox(height: 16),
    ];

    if (list.incomes.isEmpty) {
      children.add(
        EmptyView(
          icon: Icons.payments_outlined,
          message: 'Niciun venit în luna aceasta.',
          actionLabel: 'Adaugă venit',
          onAction: () => context.push(Routes.incomeNew),
        ),
      );
    } else {
      for (final day in groupByDay(list.incomes, (i) => i.date)) {
        children
          ..add(DayHeader(text: formatDayHeader(day.first.date)))
          ..add(DayCard(rows: [for (final i in day) _IncomeRow(income: i)]))
          ..add(const SizedBox(height: 12));
      }
    }

    return RefreshIndicator(
      onRefresh: () {
        _log.fine('Reîncărcare manuală pentru $month');
        return ref.refresh(monthIncomesProvider(month).future);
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

class _IncomeRow extends StatelessWidget {
  const _IncomeRow({required this.income});

  final Income income;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () {
        _log.fine('Deschid venitul ${income.id}');
        context.push(Routes.incomeEdit, extra: income);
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
                    income.incomeSourceName,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    income.personName,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  if (income.note.isNotEmpty) ...[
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
                            income.note,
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
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              // Veniturile sunt intrări de bani: suma cu verde și „+”.
              '+${formatAmount(income.amount)}',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Butonul „Economii” (doar pentru admin).
class _SavingsButton extends StatelessWidget {
  const _SavingsButton();

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(44),
        backgroundColor: AppColors.surface,
      ),
      onPressed: () {
        _log.fine('Deschid economiile');
        context.push(Routes.savings);
      },
      icon: const Icon(Icons.savings_outlined),
      label: const Text('Economii'),
    );
  }
}
