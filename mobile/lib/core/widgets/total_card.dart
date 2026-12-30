import 'package:material_ui/material_ui.dart';

import '../format/money.dart';
import '../theme.dart';

/// Cardul cu totalul lunii: eticheta, suma (text din API) și numărul de elemente.
class TotalCard extends StatelessWidget {
  const TotalCard({
    super.key,
    required this.label,
    required this.total,
    required this.countText,
  });

  final String label;
  final String total;
  final String countText;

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
              label,
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              formatAmount(total),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              countText,
              style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
