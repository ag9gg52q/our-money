import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Acasă',
          ),
          NavigationDestination(
            icon: _ComingSoon(icon: Icons.receipt_long_outlined),
            label: 'Cheltuieli',
            enabled: false,
          ),
          NavigationDestination(
            icon: _ComingSoon(icon: Icons.payments_outlined),
            label: 'Venituri',
            enabled: false,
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
