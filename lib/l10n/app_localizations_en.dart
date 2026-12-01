// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Finance App';

  @override
  String get commonBack => 'Back';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonName => 'Name';

  @override
  String get commonNote => 'Note';

  @override
  String get commonCurrency => 'Currency';

  @override
  String get commonCalculating => 'Calculating...';

  @override
  String get commonError => 'Error';

  @override
  String commonErrorWithDetails(String error) {
    return 'Error: $error';
  }

  @override
  String get commonEmptyValue => '—';

  @override
  String get commonAddTransaction => 'Add transaction';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonSearchEmpty => 'Nothing found';

  @override
  String get offlineMessage => 'No connection. Local data is available.';

  @override
  String get periodSelectTooltip => 'Select period';

  @override
  String get navHome => 'Home';

  @override
  String get navReport => 'Report';

  @override
  String get navPlan => 'Plan';

  @override
  String get navSettings => 'Settings';

  @override
  String get languageSystem => 'System';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get transactionKindIncome => 'Income';

  @override
  String get transactionKindExpense => 'Expense';

  @override
  String get transactionKindTransfer => 'Transfer';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeBank => 'Bank account';

  @override
  String get accountTypeSavings => 'Savings account';

  @override
  String get accountTypeCreditCard => 'Credit card';

  @override
  String get accountTypeDebtOwedByMe => 'Debt';

  @override
  String get accountTypeDebtOwedToMe => 'Debt owed to me';

  @override
  String get accountTypeOther => 'Other account';

  @override
  String get homeCurrentBalance => 'Current Balance';

  @override
  String homeDeltaForPeriod(String amount) {
    return '$amount for the period';
  }

  @override
  String get homeBalanceError => 'Could not calculate the balance';

  @override
  String homeUnconvertedWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Missing exchange rates: $count items',
      one: 'Missing exchange rate: $count item',
      zero: 'Missing exchange rates',
    );
    return '$_temp0';
  }

  @override
  String get homeNotificationsTooltip => 'Notifications';

  @override
  String get homeProfileSemantic => 'Profile';

  @override
  String get homeNotificationsEmpty => 'No notifications yet';

  @override
  String get homeAccountsExpandSaveError => 'Could not save the section state';

  @override
  String get homeYourMoneyTitle => 'Your Money';

  @override
  String get homeYourMoneyInfo => 'Income and expenses for the selected period';

  @override
  String get homeDetailsAction => 'Details';

  @override
  String get homeIncome => 'Income';

  @override
  String get homeExpenses => 'Expenses';

  @override
  String get homeSummaryError => 'Could not calculate income and expenses';

  @override
  String get homeSummaryErrorDetails => 'Check your data and try again.';

  @override
  String get homeActiveAccountsTitle => 'Active Accounts';

  @override
  String get homeAccountsError => 'Could not load accounts';

  @override
  String get homeAccountsErrorDetails => 'Data is stored locally. Try again.';

  @override
  String get homeAccountsEmptyTitle => 'No accounts yet';

  @override
  String get homeAccountsEmptyMessage =>
      'Add your first account to see balances.';

  @override
  String get homeAddAccountAction => 'Add account';

  @override
  String get homeAllAccountsAction => 'All accounts';

  @override
  String accountTypeCurrencySubtitle(String type, String currency) {
    return '$type · $currency';
  }

  @override
  String get homeTransactionsTitle => 'Transactions';

  @override
  String get homeTransactionsError => 'Could not load transactions';

  @override
  String get homeTransactionsErrorDetails =>
      'Try again. Data is stored locally.';

  @override
  String get homeTransactionsEmptyMessage =>
      'Add income or expense to see the history.';

  @override
  String get homeAddTransactionAction => 'Add transaction';

  @override
  String get homeAllTransactionsAction => 'All transactions';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get addSheetTitle => 'New transaction';

  @override
  String get addSheetSubtitle => 'Choose what you want to add';

  @override
  String get addSheetIncomeSubtitle => 'Money coming into an account';

  @override
  String get addSheetExpenseSubtitle => 'Money leaving an account';

  @override
  String get addSheetTransferSubtitle => 'Between your own accounts';

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get accountsLoadError => 'Could not load accounts';

  @override
  String get accountsEmptyMessage => 'No accounts yet. Add your first account.';

  @override
  String get accountNewTitle => 'New account';

  @override
  String get accountEditTitle => 'Edit account';

  @override
  String get accountDetailsTitle => 'Account details';

  @override
  String get accountNotFound => 'Account not found';

  @override
  String get accountNameRequired => 'Enter an account name';

  @override
  String get accountTypeLabel => 'Account type';

  @override
  String get accountInitialBalanceLabel => 'Initial balance';

  @override
  String get accountDebtAmountLabel => 'Debt amount';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get transactionsLoadError => 'Could not load transactions';

  @override
  String get transactionsEmpty => 'No transactions yet';

  @override
  String get transactionNewTitle => 'New transaction';

  @override
  String get transactionEditTitle => 'Edit transaction';

  @override
  String get transactionKindLabel => 'Transaction type';

  @override
  String get accountLabel => 'Account';

  @override
  String get accountTargetLabel => 'Target account';

  @override
  String transactionAmountLabel(String currency) {
    return 'Amount, $currency';
  }

  @override
  String transactionTargetAmountLabel(String currency) {
    return 'Target amount, $currency';
  }

  @override
  String get categoryLabel => 'Category';

  @override
  String get categoryNone => 'No category';

  @override
  String transactionDateLabel(String date) {
    return 'Date: $date';
  }

  @override
  String get transactionSelectAccount => 'Select an account';

  @override
  String get transactionSelectTargetAccount => 'Select a target account';

  @override
  String get overviewTitle => 'Overview';

  @override
  String get overviewQuickActionsTitle => 'Quick actions';

  @override
  String get overviewBalancesByCurrencyTitle => 'Balances by currency';

  @override
  String get overviewEmptyBalances => 'Add an account to see your finances';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesLoadError => 'Could not load categories';

  @override
  String get categoriesEmpty => 'No categories yet';

  @override
  String get categoryNewTitle => 'New category';

  @override
  String get categoryNameRequired => 'Enter a category name';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String budgetsEmptyForMonth(String month) {
    return 'No budgets for $month';
  }

  @override
  String get budgetAllExpenses => 'All expenses';

  @override
  String budgetSpentOf(String spent, String limit) {
    return 'Spent $spent of $limit';
  }

  @override
  String get budgetNewTitle => 'New budget';

  @override
  String budgetLimitLabel(String currency) {
    return 'Limit, $currency';
  }

  @override
  String get planSummaryTitle => 'Budget summary';

  @override
  String get planLimit => 'Limit';

  @override
  String get planSpent => 'Spent';

  @override
  String get planRemaining => 'Remaining';

  @override
  String get planAllCategories => 'All categories';

  @override
  String get planAddBudget => 'Add budget';

  @override
  String get planBudgetsError => 'Could not load budgets';

  @override
  String get planSummaryError => 'Could not calculate the budget summary';

  @override
  String get planNoBudgets => 'No budgets for the selected period';

  @override
  String get planStatusNormal => 'Within limit';

  @override
  String get planStatusNear => 'Near limit';

  @override
  String get planStatusExceeded => 'Limit exceeded';

  @override
  String get recurringTitle => 'Recurring transactions';

  @override
  String get recurringMaterializeTooltip => 'Create due transactions';

  @override
  String recurringCreatedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Created $count transactions',
      one: 'Created $count transaction',
      zero: 'No transactions created',
    );
    return '$_temp0';
  }

  @override
  String get recurringLoadError => 'Could not load recurring rules';

  @override
  String get recurringEmpty => 'No recurring rules yet';

  @override
  String recurringRuleTitlePattern(String kind, String amount) {
    return '$kind: $amount';
  }

  @override
  String recurringNextDay(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days, next: $date',
      one: 'Every day, next: $date',
    );
    return '$_temp0';
  }

  @override
  String recurringNextMonth(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months, next: $date',
      one: 'Every month, next: $date',
    );
    return '$_temp0';
  }

  @override
  String get recurringNewRuleTitle => 'New rule';

  @override
  String recurringAmountLabel(String currency) {
    return 'Amount, $currency';
  }

  @override
  String get recurringIntervalLabel => 'Interval';

  @override
  String get recurringUnitDay => 'day';

  @override
  String get recurringUnitMonth => 'month';

  @override
  String get recurringUnitDays => 'days';

  @override
  String get recurringUnitMonths => 'months';

  @override
  String get recurringAutoNote => 'Recurring transaction';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGeneralSection => 'General';

  @override
  String get settingsDefaultCurrencyLabel => 'Default currency';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsDirectoriesSection => 'Directories';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Licenses';

  @override
  String get settingsLicensesValue => 'Open-source components';

  @override
  String get settingsSavedSnackbar => 'Settings saved';

  @override
  String get settingsLoadError => 'Could not load settings';

  @override
  String get settingsSaveError => 'Could not save settings';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsNoExpenses => 'No expenses for the current month';

  @override
  String get reportSummaryTitle => 'Period summary';

  @override
  String get reportNet => 'Net';

  @override
  String get reportCategoriesTitle => 'Expenses by category';

  @override
  String get reportNoExpenses => 'No expenses for the selected period';

  @override
  String get reportExpensesError => 'Could not load expenses by category';

  @override
  String get reportDynamicsTitle => 'Dynamics';

  @override
  String get reportExpensesStructureTitle => 'Expenses structure';

  @override
  String get reportDynamicsError => 'Could not build dynamics';

  @override
  String get reportNetFlow => 'Net flow';

  @override
  String reportDynamicsSemantics(String period) {
    return 'Income and expense dynamics for $period';
  }

  @override
  String get reportSummaryError => 'Could not calculate the period summary';

  @override
  String get exportTitle => 'Export data';

  @override
  String get exportShowCsvTooltip => 'Show CSV';

  @override
  String get exportShowJsonTooltip => 'Show JSON';

  @override
  String get exportDescription =>
      'Export includes accounts, categories, transactions, budgets, recurring rules and the currency reference. Amounts are exported in minor units without precision loss.';

  @override
  String get exportPreparing => 'Preparing...';

  @override
  String get exportPrepareButton => 'Prepare export';

  @override
  String exportError(String error) {
    return 'Could not prepare the export: $error';
  }

  @override
  String get errorAmountEmpty => 'Enter an amount';

  @override
  String get errorAmountTooManyDecimals =>
      'Too many decimal places for this currency';

  @override
  String errorAmountInvalid(String input) {
    return 'Invalid amount: $input';
  }

  @override
  String get errorTransactionNotFound => 'Transaction not found';

  @override
  String get errorTransferTargetNotSelected => 'Select a target account';

  @override
  String get errorTransferSameAccount =>
      'A transfer to the same account is not allowed';

  @override
  String get errorTransferTargetAmountMissing => 'Target amount is missing';

  @override
  String get errorTransferTargetCurrencyMismatch =>
      'Target currency does not match the account';

  @override
  String get errorConversionRateRequired =>
      'An exchange rate is required for conversion';

  @override
  String errorNoRate(String from, String to) {
    return 'No exchange rate $from → $to';
  }

  @override
  String get errorAccountNotFound => 'Account not found';

  @override
  String get errorLedgerAtLeastOnePosting =>
      'A transaction needs at least one posting';

  @override
  String get errorLedgerPostingPositive => 'Posting amount must be positive';

  @override
  String get errorLedgerIncomeExpenseSinglePosting =>
      'Income and expense have exactly one posting';

  @override
  String get errorLedgerTransferTwoPostings =>
      'A transfer has exactly two postings';

  @override
  String get errorMoneyCurrencyMismatch =>
      'Cannot add amounts in different currencies without conversion';

  @override
  String get errorRateEmpty => 'Empty exchange rate';

  @override
  String get errorRateTooPrecise => 'Exchange rate precision is too high';

  @override
  String errorRateInvalid(String value) {
    return 'Invalid exchange rate: $value';
  }

  @override
  String get errorRateCurrencyMismatch =>
      'Exchange rate currencies do not match the transaction';

  @override
  String get errorRecurringTransferSourceMissing =>
      'A recurring transfer needs a source account';

  @override
  String get errorFinancialSpaceMissing => 'Financial space is not created';

  @override
  String get errorAmountPositive => 'Amount must be greater than zero';

  @override
  String get errorBudgetPeriodInvalid => 'Invalid budget period';

  @override
  String get errorBudgetNotFound => 'Budget not found';

  @override
  String get chartEmptyTitle => 'No data for the chart';

  @override
  String get chartEmptyMessage =>
      'There is nothing to show for the selected period.';

  @override
  String get chartNotApplicableTitle => 'Chart unavailable';

  @override
  String get chartNotApplicableMessage =>
      'This chart does not apply to the selected period.';

  @override
  String get chartErrorTitle => 'Could not build the chart';

  @override
  String get chartInvalidData => 'Chart data is invalid';

  @override
  String get chartDonutNegativeValue =>
      'The donut chart does not support negative values';

  @override
  String get chartDonutMultipleSeries =>
      'The donut chart shows a single series';

  @override
  String get chartBarSeriesLengthMismatch =>
      'Bar series must have the same number of categories';

  @override
  String get chartLoadingSemantics => 'Loading the chart';

  @override
  String chartAxisAbbreviated(String value, String suffix) {
    return '$value$suffix';
  }

  @override
  String get chartAxisSuffixThousand => 'K';

  @override
  String get chartAxisSuffixMillion => 'M';

  @override
  String get chartAxisSuffixBillion => 'B';

  @override
  String chartLegendLabel(String label, String currency) {
    return '$label · $currency';
  }

  @override
  String chartTooltipPoint(String point, String amount) {
    return '$point: $amount';
  }

  @override
  String chartTooltipSeries(String series, String amount) {
    return '$series: $amount';
  }

  @override
  String chartTooltipSeriesPoint(String series, String point, String amount) {
    return '$series · $point: $amount';
  }

  @override
  String chartDonutTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String chartSemanticsLabel(String type, String coverage, String values) {
    return 'Chart: $type. $coverage. $values';
  }

  @override
  String chartSemanticsCoverage(String first, String last) {
    return 'from $first to $last';
  }

  @override
  String chartSemanticsValue(String series, String point, String amount) {
    return '$series, $point: $amount';
  }

  @override
  String chartSemanticsPoint(int index) {
    return 'Point $index';
  }

  @override
  String chartSemanticsPointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get chartTypeLine => 'line';

  @override
  String get chartTypeBar => 'bar';

  @override
  String get chartTypeDonut => 'donut';

  @override
  String get chartTypeArea => 'area';
}
