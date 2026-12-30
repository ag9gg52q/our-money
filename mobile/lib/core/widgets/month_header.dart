import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../format/months.dart';
import '../format/text.dart';
import '../state/selected_month.dart';

/// Antetul listelor pe lună: ‹ Decembrie 2026 ›, legat de luna comună.
class MonthHeader extends ConsumerWidget {
  const MonthHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final notifier = ref.read(selectedMonthProvider.notifier);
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
              capitalize(formatYearMonth(month)),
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
