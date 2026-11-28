import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di.dart';
import '../../../app/locale/locale_provider.dart';
import '../../../core/domain/account_role.dart';
import '../../../core/domain/finance_failure.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../accounts/accounts.dart';
import '../../categories/categories.dart';
import '../../currencies/currencies.dart';
import '../../currencies/domain/amount_converter.dart';
import '../../../shared/localization/app_labels.dart';
import '../../transactions/transactions.dart';
import '../domain/home_money_summary.dart';
import '../domain/home_period.dart';
import '../domain/home_transaction_item.dart';

/// Выбранный период Home. Не сохраняется: это временное состояние экрана.
class HomePeriodController extends Notifier<HomePeriod> {
  @override
  HomePeriod build() => HomePeriod.thisMonth;

  void select(HomePeriod period) => state = period;
}

final homePeriodProvider = NotifierProvider<HomePeriodController, HomePeriod>(
  HomePeriodController.new,
);

/// Сводка баланса и доходов/расходов в валюте отчета.
final homeSummaryProvider = FutureProvider<HomeMoneySummary>((ref) async {
  final settings = await ref.watch(settingsProvider.future);
  final balances = await ref.watch(accountBalancesProvider.future);
  final transactions = await ref.watch(transactionsProvider.future);
  final currencies = await ref.watch(currenciesProvider.future);
  final period = ref.watch(homePeriodProvider);
  final converter = ref.watch(amountConverterProvider);
  final now = ref.watch(clockProvider)();

  final currencyCode = settings.defaultCurrency;
  final range = period.range(now);

  var totalBalance = BigInt.zero;
  var income = BigInt.zero;
  var expense = BigInt.zero;
  var unconvertedAccounts = 0;
  var unconvertedTransactions = 0;

  for (final item in balances) {
    final netWorthMinor =
        item.balanceMinor * BigInt.from(item.account.type.polarity);
    final converted = await _convert(
      converter,
      netWorthMinor,
      item.account.currencyCode,
      currencyCode,
    );
    if (converted == null) {
      unconvertedAccounts++;
    } else {
      totalBalance += converted;
    }
  }

  for (final record in transactions) {
    if (record.kind == TransactionKind.transfer) continue;
    final occurredAt = record.occurredAt.toLocal();
    if (!range.contains(occurredAt)) continue;

    final posting = record.postings.firstOrNull;
    if (posting == null) continue;

    final converted = await _convert(
      converter,
      posting.amountMinor,
      posting.currencyCode,
      currencyCode,
    );
    if (converted == null) {
      unconvertedTransactions++;
      continue;
    }
    if (record.kind == TransactionKind.income) {
      income += converted;
    } else {
      expense += converted;
    }
  }

  return HomeMoneySummary(
    currencyCode: currencyCode,
    decimalDigits: _digitsFor(currencies, currencyCode),
    totalBalanceMinor: totalBalance,
    incomeMinor: income,
    expenseMinor: expense,
    unconvertedAccountCount: unconvertedAccounts,
    unconvertedTransactionCount: unconvertedTransactions,
  );
});

/// Последние операции выбранного периода, подготовленные для UI.
final homeTransactionsProvider = FutureProvider<List<HomeTransactionItem>>((
  ref,
) async {
  final settings = await ref.watch(settingsProvider.future);
  final records = await ref.watch(transactionsProvider.future);
  final categories = await ref.watch(categoriesProvider.future);
  final balances = await ref.watch(accountBalancesProvider.future);
  final currencies = await ref.watch(currenciesProvider.future);
  final period = ref.watch(homePeriodProvider);
  final now = ref.watch(clockProvider)();
  final range = period.range(now);
  final l10n = ref.watch(appLocalizationsProvider).value;

  final categoryNames = {
    for (final category in categories) category.id: category.name,
  };
  final accountNames = {
    for (final item in balances) item.account.id: item.account.name,
  };

  final filtered =
      records
          .where((record) => range.contains(record.occurredAt.toLocal()))
          .toList()
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

  return filtered.map((record) {
    final source = record.postings.firstOrNull;
    final target = record.postings.length > 1 ? record.postings[1] : null;
    final currencyCode = source?.currencyCode ?? settings.defaultCurrency;
    final categoryName = record.categoryId == null
        ? null
        : categoryNames[record.categoryId];

    final sourceName = source == null ? null : accountNames[source.accountId];
    final targetName = target == null ? null : accountNames[target.accountId];
    final transferRoute = sourceName == null || targetName == null
        ? null
        : '$sourceName → $targetName';

    final note = record.note?.trim();
    final subtitle = note != null && note.isNotEmpty
        ? note
        : record.kind == TransactionKind.transfer
        ? transferRoute
        : sourceName;

    return HomeTransactionItem(
      record: record,
      title:
          categoryName ??
          l10n?.transactionKind(record.kind) ??
          record.kind.label,
      subtitle: subtitle,
      amountMinor: source?.amountMinor ?? BigInt.zero,
      currencyCode: currencyCode,
      decimalDigits: _digitsFor(currencies, currencyCode),
      occurredAt: record.occurredAt.toLocal(),
      kind: record.kind,
    );
  }).toList();
});

/// Состояние раскрытия Active Accounts, сохраненное в настройках.
class AccountsExpandedController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final settings = await ref.watch(settingsProvider.future);
    return settings.accountsExpanded;
  }

  Future<void> toggle() async {
    final current = state.value ?? false;
    final next = !current;
    state = AsyncData(next);
    try {
      final settings = await ref.read(settingsProvider.future);
      await ref
          .read(settingsRepositoryProvider)
          .save(settings.copyWith(accountsExpanded: next));
      ref.invalidate(settingsProvider);
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }
}

final accountsExpandedProvider =
    AsyncNotifierProvider<AccountsExpandedController, bool>(
      AccountsExpandedController.new,
    );

Future<BigInt?> _convert(
  AmountConverter converter,
  BigInt minor,
  String from,
  String to,
) async {
  if (from == to) return minor;
  try {
    return await converter.toCurrency(minor: minor, from: from, to: to);
  } on FinanceFailure {
    return null;
  }
}

int _digitsFor(List<Currency> currencies, String code) {
  for (final currency in currencies) {
    if (currency.code == code) return currency.decimalDigits;
  }
  return 2;
}
