import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../routes.dart';
import '../../auth/application/auth_controller.dart';
import 'home_format.dart';

final _log = Logger('HomeScreen');

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    // Router-ul aduce aici doar un user cu rol; null apare doar o clipă, la logout.
    if (user == null) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;
    _log.fine('Afișez Acasă pentru userul ${user.id}');

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Text(
            formatHomeDate(DateTime.now()).toUpperCase(),
            style: textTheme.labelLarge?.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Bună ziua, ${user.displayName}',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            homeIntro(user),
            style: textTheme.bodyLarge?.copyWith(color: AppColors.inkSoft),
          ),
          if (user.household != null) ...[
            const SizedBox(height: 20),
            _HouseholdCard(name: user.household!.name),
          ],
          const SizedBox(height: 20),
          _QuickAction(
            icon: Icons.add,
            title: 'Adaugă cheltuială',
            description: 'Completează data, categoria, magazinul și suma.',
            color: AppColors.accent,
            background: AppColors.accentSoft,
            onTap: () {
              _log.fine('Acasă → adaugă cheltuială');
              context.push(Routes.expenseNew);
            },
          ),
          const SizedBox(height: 12),
          _QuickAction(
            icon: Icons.south_west,
            title: 'Adaugă venit',
            description: 'Salariu, bonus sau alte intrări de bani.',
            color: AppColors.info,
            background: AppColors.infoSoft,
            onTap: () {
              _log.fine('Acasă → adaugă venit');
              context.push(Routes.incomeNew);
            },
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () {
              _log.info('Utilizatorul iese din cont');
              ref.read(authControllerProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Ieși'),
          ),
        ],
      ),
    );
  }
}

class _HouseholdCard extends StatelessWidget {
  const _HouseholdCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.home_outlined, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gospodăria',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card de acțiune rapidă; fără [onTap] e dezactivat și marcat „În curând”.
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.background,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final Color background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(appRadius),
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (enabled)
                  const Icon(Icons.chevron_right, color: AppColors.muted)
                else
                  const _SoonChip(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SoonChip extends StatelessWidget {
  const _SoonChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.warmSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Text(
        'În curând',
        style: TextStyle(
          color: AppColors.warm,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
