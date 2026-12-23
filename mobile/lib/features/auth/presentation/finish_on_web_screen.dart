import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../application/auth_controller.dart';

final _log = Logger('FinishOnWebScreen');

class FinishOnWebScreen extends ConsumerWidget {
  const FinishOnWebScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    final textTheme = Theme.of(context).textTheme;
    _log.fine('Afișez ecranul „finalizează pe site”');

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.home_work_outlined,
                size: 48,
                color: AppColors.accent,
              ),
              const SizedBox(height: 16),
              Text(
                'Mai ai un pas',
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Contul tău nu face încă parte dintr-o gospodărie. '
                'Creează una sau alătură-te pe site, apoi revino.',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(color: AppColors.inkSoft),
              ),
              if (user != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Conectat ca ${user.username}',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ],
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  _log.fine('Reverific contul');
                  ref.invalidate(authControllerProvider);
                },
                child: const Text('Reîncearcă'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () {
                  _log.info('Utilizatorul iese din cont');
                  ref.read(authControllerProvider.notifier).logout();
                },
                child: const Text('Ieși'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
