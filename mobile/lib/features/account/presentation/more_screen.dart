import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/form_parts.dart';
import '../../../routes.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/data/user.dart';
import '../application/account_actions.dart';

final _log = Logger('MoreScreen');

/// Tab-ul „Mai mult”: contul, schimbarea parolei, ieșirea din gospodărie și din cont.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _leaveHousehold(
    BuildContext context,
    WidgetRef ref,
    User user,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmAction(
      context,
      title: 'Ieși din gospodărie',
      message:
          'Ieși din gospodăria ${user.household?.name ?? ''}. '
          'Datele introduse de tine rămân în gospodărie.',
      confirmLabel: 'Ieși din gospodărie',
      cancelLabel: 'Renunță',
      destructive: true,
    );
    if (!confirmed) return;

    _log.info('Userul ${user.id} iese din gospodărie');
    try {
      await ref.read(accountActionsProvider).leaveHousehold();
    } on ApiException catch (error) {
      // Refuzurile serverului (ultimul membru, singurul admin) au mesaje clare.
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmAction(
      context,
      title: 'Ieși din cont',
      message: 'Te deconectezi de pe acest telefon.',
      confirmLabel: 'Ieși din cont',
      cancelLabel: 'Renunță',
    );
    if (!confirmed) return;
    _log.info('Utilizatorul iese din cont');
    await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).value;
    // Router-ul aduce aici doar un user cu rol; null apare doar o clipă, la logout.
    if (user == null) return const SizedBox.shrink();
    _log.fine('Afișez „Mai mult”');

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          _AccountCard(user: user),
          const SizedBox(height: 20),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _MenuItem(
                  icon: Icons.lock_outline,
                  title: 'Schimbă parola',
                  onTap: () {
                    _log.fine('Deschid schimbarea parolei');
                    context.push(Routes.changePassword);
                  },
                ),
                const Divider(height: 1, color: AppColors.line),
                _MenuItem(
                  icon: Icons.group_remove_outlined,
                  title: 'Ieși din gospodărie',
                  color: AppColors.danger,
                  showChevron: false,
                  onTap: () => _leaveHousehold(context, ref, user),
                ),
                const Divider(height: 1, color: AppColors.line),
                _MenuItem(
                  icon: Icons.logout,
                  title: 'Ieși din cont',
                  showChevron: false,
                  onTap: () => _logout(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fullName = [
      user.firstName,
      user.lastName,
    ].where((part) => part.isNotEmpty).join(' ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.accentSoft,
              foregroundColor: AppColors.accent,
              child: Text(
                user.displayName.characters.first.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fullName.isEmpty ? user.username : fullName,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (fullName.isNotEmpty)
                    Text(
                      user.username,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    '${user.household?.name ?? ''} · '
                    '${user.isAdmin ? 'Administrator' : 'Membru'}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.inkSoft,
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

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.inkSoft),
      title: Text(
        title,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
      trailing: showChevron
          ? const Icon(Icons.chevron_right, color: AppColors.muted)
          : null,
      onTap: onTap,
    );
  }
}
