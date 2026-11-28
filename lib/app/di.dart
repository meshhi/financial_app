import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/database/app_database.dart';
import '../core/services/clock.dart';
import '../core/services/id_generator.dart';
import '../core/services/ledger.dart';
import '../features/accounts/data/account_repository_impl.dart';
import '../features/accounts/domain/account_repository.dart';
import '../features/analytics/domain/analytics_service.dart';
import '../features/budgets/data/budget_repository_impl.dart';
import '../features/budgets/domain/budget_repository.dart';
import '../features/budgets/domain/budget_service.dart';
import '../features/categories/data/category_repository_impl.dart';
import '../features/categories/domain/category_repository.dart';
import '../features/currencies/data/currency_repository_impl.dart';
import '../features/currencies/domain/amount_converter.dart';
import '../features/currencies/domain/currency_repository.dart';
import '../features/export/domain/export_service.dart';
import '../features/recurring/data/recurring_repository_impl.dart';
import '../features/recurring/domain/recurring_repository.dart';
import '../features/recurring/domain/recurring_service.dart';
import '../features/settings/data/settings_repository_impl.dart';
import '../features/settings/domain/app_settings.dart';
import '../features/settings/domain/settings_repository.dart';
import '../features/transactions/data/transaction_repository_impl.dart';
import '../features/transactions/domain/transaction_repository.dart';
import '../features/transactions/domain/transaction_service.dart';

part 'di.g.dart';

@riverpod
AppDatabase appDatabase(Ref ref) => AppDatabase();

@riverpod
AccountRepository accountRepository(Ref ref) =>
    AccountRepositoryImpl(ref.watch(appDatabaseProvider));

@riverpod
CategoryRepository categoryRepository(Ref ref) =>
    CategoryRepositoryImpl(ref.watch(appDatabaseProvider));

@riverpod
CurrencyRepository currencyRepository(Ref ref) =>
    CurrencyRepositoryImpl(ref.watch(appDatabaseProvider));

@riverpod
TransactionRepository transactionRepository(Ref ref) =>
    TransactionRepositoryImpl(ref.watch(appDatabaseProvider));

@riverpod
BudgetRepository budgetRepository(Ref ref) =>
    BudgetRepositoryImpl(ref.watch(appDatabaseProvider));

@riverpod
RecurringRepository recurringRepository(Ref ref) =>
    RecurringRepositoryImpl(ref.watch(appDatabaseProvider));

@riverpod
SettingsRepository settingsRepository(Ref ref) =>
    SettingsRepositoryImpl(ref.watch(appDatabaseProvider));

@riverpod
IdGenerator idGenerator(Ref ref) => const IdGenerator();

@riverpod
Clock clock(Ref ref) => systemClock;

@riverpod
Ledger ledger(Ref ref) => const Ledger();

@riverpod
AmountConverter amountConverter(Ref ref) =>
    AmountConverter(ref.watch(currencyRepositoryProvider));

@riverpod
TransactionService transactionService(Ref ref) => TransactionService(
  accounts: ref.watch(accountRepositoryProvider),
  transactions: ref.watch(transactionRepositoryProvider),
  ids: ref.watch(idGeneratorProvider),
  clock: ref.watch(clockProvider),
  ledger: ref.watch(ledgerProvider),
);

@riverpod
BudgetService budgetService(Ref ref) => BudgetService(
  ref.watch(transactionRepositoryProvider),
  ref.watch(amountConverterProvider),
);

@riverpod
RecurringService recurringService(Ref ref) => RecurringService(
  rules: ref.watch(recurringRepositoryProvider),
  transactions: ref.watch(transactionRepositoryProvider),
  transactionService: ref.watch(transactionServiceProvider),
  clock: ref.watch(clockProvider),
);

@riverpod
AnalyticsService analyticsService(Ref ref) => AnalyticsService(
  ref.watch(transactionRepositoryProvider),
  ref.watch(categoryRepositoryProvider),
  ref.watch(amountConverterProvider),
);

@riverpod
ExportService exportService(Ref ref) => ExportService(
  ref.watch(accountRepositoryProvider),
  ref.watch(categoryRepositoryProvider),
  ref.watch(transactionRepositoryProvider),
  ref.watch(budgetRepositoryProvider),
  ref.watch(recurringRepositoryProvider),
  ref.watch(currencyRepositoryProvider),
);

@riverpod
Future<AppSettings> settings(Ref ref) =>
    ref.watch(settingsRepositoryProvider).load();
