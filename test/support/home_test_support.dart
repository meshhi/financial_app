import 'package:finance_app/app/di.dart';
import 'package:finance_app/core/domain/account_role.dart';
import 'package:finance_app/core/domain/exchange_rate.dart';
import 'package:finance_app/core/domain/posting.dart';
import 'package:finance_app/core/domain/posting_effect.dart';
import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/currencies/domain/currency_repository.dart';
import 'package:finance_app/features/home/presentation/home_screen.dart';
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:finance_app/features/settings/domain/settings_repository.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';

import 'package:finance_app/l10n/app_localizations.dart';

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({AppSettings? initial})
    : value =
          initial ??
          const AppSettings(
            defaultCurrency: 'RUB',
            themeMode: ThemeModeSetting.light,
            locale: 'ru',
            activeSpaceId: 'space-1',
          );

  AppSettings value;
  int saveCount = 0;
  Object? loadError;
  Object? saveError;

  @override
  Future<AppSettings> load() async {
    if (loadError != null) throw loadError!;
    return value;
  }

  @override
  Future<void> save(AppSettings settings) async {
    if (saveError != null) throw saveError!;
    value = settings;
    saveCount++;
  }
}

class FakeCurrencyRepository implements CurrencyRepository {
  FakeCurrencyRepository({
    List<Currency>? currencies,
    Map<String, ExactRate>? rates,
  }) : _currencies = currencies ?? const [rub],
       _rates = rates ?? const {};

  final List<Currency> _currencies;
  final Map<String, ExactRate> _rates;

  @override
  Stream<List<Currency>> watchAll() => Stream.value(_currencies);

  @override
  Future<List<Currency>> getAll() async => _currencies;

  @override
  Future<Currency?> find(String code) async =>
      _currencies.where((currency) => currency.code == code).firstOrNull;

  @override
  Future<ExactRate?> referenceRate(String from, String to) async =>
      _rates['$from>$to'];

  @override
  Future<void> upsertReferenceRate(ExactRate rate) async {
    _rates['${rate.fromCode}>${rate.toCode}'] = rate;
  }
}

const rub = Currency(
  code: 'RUB',
  name: 'Российский рубль',
  symbol: '₽',
  decimalDigits: 2,
);

final fixedNow = DateTime(2026, 11, 28, 12);

final bankAccount = Account(
  id: 'account-1',
  spaceId: 'space-1',
  name: 'Основной',
  type: AccountType.bank,
  currencyCode: 'RUB',
  initialBalanceMinor: BigInt.from(123456),
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

final bankBalance = AccountBalance(bankAccount, BigInt.from(123456));

final cafeCategory = Category(
  id: 'category-1',
  spaceId: 'space-1',
  name: 'Кафе',
  kind: TransactionKind.expense,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

final cafeExpense = TransactionRecord(
  id: 'transaction-1',
  spaceId: 'space-1',
  kind: TransactionKind.expense,
  categoryId: 'category-1',
  note: 'Обед',
  occurredAt: DateTime(2026, 11, 28, 13).toUtc(),
  createdAt: DateTime.utc(2026, 11, 28, 13),
  updatedAt: DateTime.utc(2026, 11, 28, 13),
  postings: [
    Posting(
      id: 'posting-1',
      transactionId: 'transaction-1',
      accountId: 'account-1',
      amountMinor: BigInt.from(15000),
      effect: PostingEffect.decrease,
      currencyCode: 'RUB',
    ),
  ],
);

List<Override> homeOverrides({
  required FakeSettingsRepository settings,
  required Stream<List<AccountBalance>> balances,
  required Stream<List<TransactionRecord>> transactions,
  Stream<List<Category>>? categories,
  List<Currency> currencies = const [rub],
}) {
  return [
    settingsRepositoryProvider.overrideWithValue(settings),
    currencyRepositoryProvider.overrideWithValue(
      FakeCurrencyRepository(currencies: currencies),
    ),
    clockProvider.overrideWithValue(() => fixedNow),
    accountBalancesProvider.overrideWith((ref) => balances),
    transactionsProvider.overrideWith((ref) => transactions),
    categoriesProvider.overrideWith(
      (ref) => categories ?? Stream.value([cafeCategory]),
    ),
    currenciesProvider.overrideWith((ref) => Stream.value(currencies)),
  ];
}

Widget buildHomeApp({required List<Override> overrides, String locale = 'ru'}) {
  return buildScreenApp(
    child: const HomeScreen(),
    overrides: overrides,
    locale: locale,
  );
}

Widget buildScreenApp({
  required Widget child,
  required List<Override> overrides,
  String locale = 'ru',
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: Locale(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, appChild) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: appChild!,
      ),
      home: AppScaffold(body: child),
    ),
  );
}
