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

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          GoRoute(
            path: '/overview',
            builder: (context, state) => const OverviewScreen(),
          ),
          GoRoute(
            path: '/accounts',
            builder: (context, state) => const AccountsScreen(),
          ),
          GoRoute(
            path: '/accounts/new',
            builder: (context, state) => const AccountEditorScreen(),
          ),
          GoRoute(
            path: '/accounts/:id/edit',
            builder: (context, state) =>
                AccountEditorScreen(accountId: state.pathParameters['id']),
          ),
          GoRoute(
            path: '/accounts/:id',
            builder: (context, state) =>
                AccountDetailsScreen(accountId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/transactions',
            builder: (context, state) => const TransactionsScreen(),
          ),
          GoRoute(
            path: '/transactions/new',
            builder: (context, state) =>
                TransactionEditorScreen(kind: _kindFromQuery(state)),
          ),
          GoRoute(
            path: '/transactions/:id/edit',
            builder: (context, state) => TransactionEditorScreen(
              transactionId: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            path: '/categories',
            builder: (context, state) => const CategoriesScreen(),
          ),
          GoRoute(
            path: '/budgets',
            builder: (context, state) => const BudgetsScreen(),
          ),
          GoRoute(
            path: '/plan',
            builder: (context, state) => const BudgetsScreen(),
          ),
          GoRoute(
            path: '/recurring',
            builder: (context, state) => const RecurringScreen(),
          ),
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/report',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/export',
            builder: (context, state) => const ExportScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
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
