import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

final _log = Logger('AppShell');

/// Bara de tab-uri de jos. Tab-urile active corespund ramurilor din router
/// (0 = Acasă, 1 = Cheltuieli, 2 = Venituri); Mai mult e încă „În curând”.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _selectTab(int index) {
    _log.fine('Tab ales: $index');
    // Apăsarea pe tab-ul deja activ îl readuce la ecranul lui de pornire.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Acasă',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Cheltuieli',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Venituri',
          ),
          NavigationDestination(
            icon: _ComingSoon(icon: Icons.more_horiz),
            label: 'Mai mult',
            enabled: false,
          ),
        ],
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Badge(
      label: const Text('În curând'),
      backgroundColor: AppColors.warmSoft,
      textColor: AppColors.warm,
      alignment: Alignment.topCenter,
      offset: const Offset(-24, -16),
      child: Icon(icon),
    );
  }
}
