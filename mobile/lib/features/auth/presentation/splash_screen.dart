import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme.dart';
import '../application/auth_controller.dart';

final _log = Logger('SplashScreen');

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    if (auth.hasError && !auth.isLoading) {
      final error = auth.error;
      final message = error is ApiException
          ? error.message
          : 'A apărut o eroare neașteptată.';
      _log.fine('Afișez eroarea de pornire: $message');
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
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
                  onPressed: () {
                    _log.fine('Reîncerc verificarea sesiunii');
                    ref.invalidate(authControllerProvider);
                  },
                  child: const Text('Reîncearcă'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    _log.fine('Afișez încărcarea');
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
