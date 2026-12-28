import 'package:material_ui/material_ui.dart';

import '../format/text.dart';
import '../theme.dart';

/// Eroare cu buton „Reîncearcă” (listă care nu s-a putut încărca).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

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

/// Listă goală: iconiță, text și un buton de adăugare.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(message, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: onAction,
            icon: const Icon(Icons.add),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

/// Antetul unei zile într-o listă grupată: „Miercuri, 23 decembrie”.
class DayHeader extends StatelessWidget {
  const DayHeader({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
      child: Text(
        capitalize(text),
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: AppColors.muted, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Cardul unei zile: rândurile ei, despărțite de linii subțiri.
class DayCard extends StatelessWidget {
  const DayCard({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.line),
            rows[i],
          ],
        ],
      ),
    );
  }
}

/// Grupează pe zile o listă deja sortată după dată (cele mai noi primele): un grup nou la
/// fiecare schimbare de zi, într-o singură trecere.
List<List<T>> groupByDay<T>(List<T> items, DateTime Function(T) dateOf) {
  final days = <List<T>>[];
  for (final item in items) {
    if (days.isEmpty || dateOf(days.last.first) != dateOf(item)) {
      days.add([item]);
    } else {
      days.last.add(item);
    }
  }
  return days;
}
