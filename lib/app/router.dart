import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/domain/transaction_kind.dart';
import '../features/accounts/presentation/account_details_screen.dart';
import '../features/accounts/presentation/account_editor_screen.dart';
import '../features/accounts/presentation/accounts_screen.dart';
import '../features/analytics/presentation/analytics_screen.dart';
import '../features/budgets/presentation/budgets_screen.dart';
import '../features/categories/presentation/categories_screen.dart';
import '../features/export/presentation/export_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/recurring/presentation/recurring_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/transactions/presentation/overview_screen.dart';
import '../features/transactions/presentation/transaction_editor_screen.dart';
import '../features/transactions/presentation/transactions_screen.dart';
import 'shell.dart';

const _rootPaths = {'/', '/report', '/plan', '/settings'};

/// Корневые вкладки открываются без анимации, вложенные экраны — с
/// горизонтальным Cupertino-переходом, поддерживающим свайп назад на Android.
Page<Object?> _screenPage(String path, Widget child) =>
    _rootPaths.contains(path)
    ? NoTransitionPage(child: child)
    : CupertinoPage(child: child);

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) =>
                _screenPage('/', const HomeScreen()),
          ),
          GoRoute(
            path: '/overview',
            pageBuilder: (context, state) =>
                _screenPage('/overview', const OverviewScreen()),
          ),
          GoRoute(
            path: '/accounts',
            pageBuilder: (context, state) =>
                _screenPage('/accounts', const AccountsScreen()),
          ),
          GoRoute(
            path: '/accounts/new',
            pageBuilder: (context, state) =>
                _screenPage('/accounts/new', const AccountEditorScreen()),
          ),
          GoRoute(
            path: '/accounts/:id/edit',
            pageBuilder: (context, state) => _screenPage(
              '/accounts/:id/edit',
              AccountEditorScreen(accountId: state.pathParameters['id']),
            ),
          ),
          GoRoute(
            path: '/accounts/:id',
            pageBuilder: (context, state) => _screenPage(
              '/accounts/:id',
              AccountDetailsScreen(accountId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/transactions',
            pageBuilder: (context, state) =>
                _screenPage('/transactions', const TransactionsScreen()),
          ),
          GoRoute(
            path: '/transactions/new',
            pageBuilder: (context, state) => _screenPage(
              '/transactions/new',
              TransactionEditorScreen(kind: _kindFromQuery(state)),
            ),
          ),
          GoRoute(
            path: '/transactions/:id/edit',
            pageBuilder: (context, state) => _screenPage(
              '/transactions/:id/edit',
              TransactionEditorScreen(
                transactionId: state.pathParameters['id'],
              ),
            ),
          ),
          GoRoute(
            path: '/categories',
            pageBuilder: (context, state) =>
                _screenPage('/categories', const CategoriesScreen()),
          ),
          GoRoute(
            path: '/budgets',
            pageBuilder: (context, state) =>
                _screenPage('/budgets', const BudgetsScreen()),
          ),
          GoRoute(
            path: '/plan',
            pageBuilder: (context, state) =>
                _screenPage('/plan', const BudgetsScreen()),
          ),
          GoRoute(
            path: '/recurring',
            pageBuilder: (context, state) =>
                _screenPage('/recurring', const RecurringScreen()),
          ),
          GoRoute(
            path: '/analytics',
            pageBuilder: (context, state) =>
                _screenPage('/analytics', const AnalyticsScreen()),
          ),
          GoRoute(
            path: '/report',
            pageBuilder: (context, state) =>
                _screenPage('/report', const AnalyticsScreen()),
          ),
          GoRoute(
            path: '/export',
            pageBuilder: (context, state) =>
                _screenPage('/export', const ExportScreen()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                _screenPage('/settings', const SettingsScreen()),
          ),
        ],
      ),
    ],
  );
});

TransactionKind _kindFromQuery(GoRouterState state) {
  final value = state.uri.queryParameters['kind'];
  return switch (value) {
    'income' => TransactionKind.income,
    'transfer' => TransactionKind.transfer,
    _ => TransactionKind.expense,
  };
}
