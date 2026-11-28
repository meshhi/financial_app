import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../features/home/presentation/add_transaction_sheet.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final colors = context.appColors;
    final showNavigation = _showsNavigation(location);

    return Scaffold(
      backgroundColor: colors.background,
      body: child,
      bottomNavigationBar: showNavigation
          ? AppBottomNavigation(
              selectedIndex: _selectedIndex(location),
              onDestinationSelected: (index) => _navigate(context, index),
              onAddPressed: () => _openAddSheet(context),
            )
          : null,
    );
  }

  int _selectedIndex(String location) {
    if (location == '/') return 0;
    if (location.startsWith('/report') || location.startsWith('/analytics')) {
      return 1;
    }
    if (location.startsWith('/plan') || location.startsWith('/budgets')) {
      return 2;
    }
    if (location.startsWith('/settings') ||
        location.startsWith('/categories') ||
        location.startsWith('/recurring') ||
        location.startsWith('/export')) {
      return 3;
    }
    return -1;
  }

  bool _showsNavigation(String location) {
    if (location == '/transactions/new') return false;
    if (location.startsWith('/transactions/') && location.endsWith('/edit')) {
      return false;
    }
    if (location == '/accounts/new') return false;
    if (location.startsWith('/accounts/') && location != '/accounts') {
      return false;
    }
    return true;
  }

  void _navigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/');
      case 1:
        context.go('/report');
      case 2:
        context.go('/plan');
      case 3:
        context.go('/settings');
    }
  }

  Future<void> _openAddSheet(BuildContext context) async {
    final kind = await showAddTransactionSheet(context);
    if (kind == null || !context.mounted) return;
    context.go('/transactions/new?kind=${kind.name}');
  }
}
