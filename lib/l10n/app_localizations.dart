import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance App'**
  String get appTitle;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get commonName;

  /// No description provided for @commonNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get commonNote;

  /// No description provided for @commonCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get commonCurrency;

  /// No description provided for @commonCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating...'**
  String get commonCalculating;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// No description provided for @commonErrorWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String commonErrorWithDetails(String error);

  /// No description provided for @commonEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get commonEmptyValue;

  /// No description provided for @commonAddTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get commonAddTransaction;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get commonSearchEmpty;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'No connection. Local data is available.'**
  String get offlineMessage;

  /// No description provided for @periodSelectTooltip.
  ///
  /// In en, this message translates to:
  /// **'Select period'**
  String get periodSelectTooltip;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get navReport;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @transactionKindIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get transactionKindIncome;

  /// No description provided for @transactionKindExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get transactionKindExpense;

  /// No description provided for @transactionKindTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transactionKindTransfer;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get accountTypeBank;

  /// No description provided for @accountTypeSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings account'**
  String get accountTypeSavings;

  /// No description provided for @accountTypeCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get accountTypeCreditCard;

  /// No description provided for @accountTypeDebtOwedByMe.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get accountTypeDebtOwedByMe;

  /// No description provided for @accountTypeDebtOwedToMe.
  ///
  /// In en, this message translates to:
  /// **'Debt owed to me'**
  String get accountTypeDebtOwedToMe;

  /// No description provided for @accountTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other account'**
  String get accountTypeOther;

  /// No description provided for @homeCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get homeCurrentBalance;

  /// No description provided for @homeDeltaForPeriod.
  ///
  /// In en, this message translates to:
  /// **'{amount} for the period'**
  String homeDeltaForPeriod(String amount);

  /// No description provided for @homeBalanceError.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate the balance'**
  String get homeBalanceError;

  /// No description provided for @homeUnconvertedWarning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Missing exchange rates} one{Missing exchange rate: {count} item} other{Missing exchange rates: {count} items}}'**
  String homeUnconvertedWarning(int count);

  /// No description provided for @homeNotificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotificationsTooltip;

  /// No description provided for @homeProfileSemantic.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeProfileSemantic;

  /// No description provided for @homeNotificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get homeNotificationsEmpty;

  /// No description provided for @homeAccountsExpandSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the section state'**
  String get homeAccountsExpandSaveError;

  /// No description provided for @homeYourMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Money'**
  String get homeYourMoneyTitle;

  /// No description provided for @homeYourMoneyInfo.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses for the selected period'**
  String get homeYourMoneyInfo;

  /// No description provided for @homeDetailsAction.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get homeDetailsAction;

  /// No description provided for @homeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get homeIncome;

  /// No description provided for @homeExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get homeExpenses;

  /// No description provided for @homeSummaryError.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate income and expenses'**
  String get homeSummaryError;

  /// No description provided for @homeSummaryErrorDetails.
  ///
  /// In en, this message translates to:
  /// **'Check your data and try again.'**
  String get homeSummaryErrorDetails;

  /// No description provided for @homeActiveAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Accounts'**
  String get homeActiveAccountsTitle;

  /// No description provided for @homeAccountsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load accounts'**
  String get homeAccountsError;

  /// No description provided for @homeAccountsErrorDetails.
  ///
  /// In en, this message translates to:
  /// **'Data is stored locally. Try again.'**
  String get homeAccountsErrorDetails;

  /// No description provided for @homeAccountsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get homeAccountsEmptyTitle;

  /// No description provided for @homeAccountsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first account to see balances.'**
  String get homeAccountsEmptyMessage;

  /// No description provided for @homeAddAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get homeAddAccountAction;

  /// No description provided for @homeAllAccountsAction.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get homeAllAccountsAction;

  /// No description provided for @accountTypeCurrencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{type} · {currency}'**
  String accountTypeCurrencySubtitle(String type, String currency);

  /// No description provided for @homeTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get homeTransactionsTitle;

  /// No description provided for @homeTransactionsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load transactions'**
  String get homeTransactionsError;

  /// No description provided for @homeTransactionsErrorDetails.
  ///
  /// In en, this message translates to:
  /// **'Try again. Data is stored locally.'**
  String get homeTransactionsErrorDetails;

  /// No description provided for @homeTransactionsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add income or expense to see the history.'**
  String get homeTransactionsEmptyMessage;

  /// No description provided for @homeAddTransactionAction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get homeAddTransactionAction;

  /// No description provided for @homeAllTransactionsAction.
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get homeAllTransactionsAction;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// No description provided for @addSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get addSheetTitle;

  /// No description provided for @addSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what you want to add'**
  String get addSheetSubtitle;

  /// No description provided for @addSheetIncomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Money coming into an account'**
  String get addSheetIncomeSubtitle;

  /// No description provided for @addSheetExpenseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Money leaving an account'**
  String get addSheetExpenseSubtitle;

  /// No description provided for @addSheetTransferSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Between your own accounts'**
  String get addSheetTransferSubtitle;

  /// No description provided for @accountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsTitle;

  /// No description provided for @accountsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load accounts'**
  String get accountsLoadError;

  /// No description provided for @accountsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet. Add your first account.'**
  String get accountsEmptyMessage;

  /// No description provided for @accountNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get accountNewTitle;

  /// No description provided for @accountEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accountEditTitle;

  /// No description provided for @accountDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get accountDetailsTitle;

  /// No description provided for @accountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found'**
  String get accountNotFound;

  /// No description provided for @accountNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an account name'**
  String get accountNameRequired;

  /// No description provided for @accountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountTypeLabel;

  /// No description provided for @accountInitialBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Initial balance'**
  String get accountInitialBalanceLabel;

  /// No description provided for @accountDebtAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Debt amount'**
  String get accountDebtAmountLabel;

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @transactionsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load transactions'**
  String get transactionsLoadError;

  /// No description provided for @transactionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get transactionsEmpty;

  /// No description provided for @transactionNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get transactionNewTitle;

  /// No description provided for @transactionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get transactionEditTitle;

  /// No description provided for @transactionKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction type'**
  String get transactionKindLabel;

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountLabel;

  /// No description provided for @accountTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target account'**
  String get accountTargetLabel;

  /// No description provided for @transactionAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount, {currency}'**
  String transactionAmountLabel(String currency);

  /// No description provided for @transactionTargetAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Target amount, {currency}'**
  String transactionTargetAmountLabel(String currency);

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @categoryNone.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get categoryNone;

  /// No description provided for @transactionDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String transactionDateLabel(String date);

  /// No description provided for @transactionSelectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select an account'**
  String get transactionSelectAccount;

  /// No description provided for @transactionSelectTargetAccount.
  ///
  /// In en, this message translates to:
  /// **'Select a target account'**
  String get transactionSelectTargetAccount;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTitle;

  /// No description provided for @overviewQuickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get overviewQuickActionsTitle;

  /// No description provided for @overviewBalancesByCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Balances by currency'**
  String get overviewBalancesByCurrencyTitle;

  /// No description provided for @overviewEmptyBalances.
  ///
  /// In en, this message translates to:
  /// **'Add an account to see your finances'**
  String get overviewEmptyBalances;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load categories'**
  String get categoriesLoadError;

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get categoriesEmpty;

  /// No description provided for @categoryNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryNewTitle;

  /// No description provided for @categoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a category name'**
  String get categoryNameRequired;

  /// No description provided for @budgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetsTitle;

  /// No description provided for @budgetsEmptyForMonth.
  ///
  /// In en, this message translates to:
  /// **'No budgets for {month}'**
  String budgetsEmptyForMonth(String month);

  /// No description provided for @budgetAllExpenses.
  ///
  /// In en, this message translates to:
  /// **'All expenses'**
  String get budgetAllExpenses;

  /// No description provided for @budgetSpentOf.
  ///
  /// In en, this message translates to:
  /// **'Spent {spent} of {limit}'**
  String budgetSpentOf(String spent, String limit);

  /// No description provided for @budgetNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New budget'**
  String get budgetNewTitle;

  /// No description provided for @budgetLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Limit, {currency}'**
  String budgetLimitLabel(String currency);

  /// No description provided for @planSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget summary'**
  String get planSummaryTitle;

  /// No description provided for @planLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get planLimit;

  /// No description provided for @planSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get planSpent;

  /// No description provided for @planRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get planRemaining;

  /// No description provided for @planAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get planAllCategories;

  /// No description provided for @planAddBudget.
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get planAddBudget;

  /// No description provided for @planBudgetsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load budgets'**
  String get planBudgetsError;

  /// No description provided for @planSummaryError.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate the budget summary'**
  String get planSummaryError;

  /// No description provided for @planNoBudgets.
  ///
  /// In en, this message translates to:
  /// **'No budgets for the selected period'**
  String get planNoBudgets;

  /// No description provided for @planStatusNormal.
  ///
  /// In en, this message translates to:
  /// **'Within limit'**
  String get planStatusNormal;

  /// No description provided for @planStatusNear.
  ///
  /// In en, this message translates to:
  /// **'Near limit'**
  String get planStatusNear;

  /// No description provided for @planStatusExceeded.
  ///
  /// In en, this message translates to:
  /// **'Limit exceeded'**
  String get planStatusExceeded;

  /// No description provided for @recurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions'**
  String get recurringTitle;

  /// No description provided for @recurringMaterializeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Create due transactions'**
  String get recurringMaterializeTooltip;

  /// No description provided for @recurringCreatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No transactions created} one{Created {count} transaction} other{Created {count} transactions}}'**
  String recurringCreatedSnackbar(int count);

  /// No description provided for @recurringLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load recurring rules'**
  String get recurringLoadError;

  /// No description provided for @recurringEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recurring rules yet'**
  String get recurringEmpty;

  /// No description provided for @recurringRuleTitlePattern.
  ///
  /// In en, this message translates to:
  /// **'{kind}: {amount}'**
  String recurringRuleTitlePattern(String kind, String amount);

  /// No description provided for @recurringNextDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Every day, next: {date}} other{Every {count} days, next: {date}}}'**
  String recurringNextDay(int count, String date);

  /// No description provided for @recurringNextMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Every month, next: {date}} other{Every {count} months, next: {date}}}'**
  String recurringNextMonth(int count, String date);

  /// No description provided for @recurringNewRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'New rule'**
  String get recurringNewRuleTitle;

  /// No description provided for @recurringAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount, {currency}'**
  String recurringAmountLabel(String currency);

  /// No description provided for @recurringIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get recurringIntervalLabel;

  /// No description provided for @recurringUnitDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get recurringUnitDay;

  /// No description provided for @recurringUnitMonth.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get recurringUnitMonth;

  /// No description provided for @recurringUnitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get recurringUnitDays;

  /// No description provided for @recurringUnitMonths.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get recurringUnitMonths;

  /// No description provided for @recurringAutoNote.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction'**
  String get recurringAutoNote;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsGeneralSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneralSection;

  /// No description provided for @settingsDefaultCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get settingsDefaultCurrencyLabel;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeLabel;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsDirectoriesSection.
  ///
  /// In en, this message translates to:
  /// **'Directories'**
  String get settingsDirectoriesSection;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get settingsLicenses;

  /// No description provided for @settingsLicensesValue.
  ///
  /// In en, this message translates to:
  /// **'Open-source components'**
  String get settingsLicensesValue;

  /// No description provided for @settingsSavedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSavedSnackbar;

  /// No description provided for @settingsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load settings'**
  String get settingsLoadError;

  /// No description provided for @settingsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings'**
  String get settingsSaveError;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses for the current month'**
  String get analyticsNoExpenses;

  /// No description provided for @reportSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Period summary'**
  String get reportSummaryTitle;

  /// No description provided for @reportNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get reportNet;

  /// No description provided for @reportCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category'**
  String get reportCategoriesTitle;

  /// No description provided for @reportNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses for the selected period'**
  String get reportNoExpenses;

  /// No description provided for @reportExpensesError.
  ///
  /// In en, this message translates to:
  /// **'Could not load expenses by category'**
  String get reportExpensesError;

  /// No description provided for @reportDynamicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Dynamics'**
  String get reportDynamicsTitle;

  /// No description provided for @reportExpensesStructureTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses structure'**
  String get reportExpensesStructureTitle;

  /// No description provided for @reportDynamicsError.
  ///
  /// In en, this message translates to:
  /// **'Could not build dynamics'**
  String get reportDynamicsError;

  /// No description provided for @reportNetFlow.
  ///
  /// In en, this message translates to:
  /// **'Net flow'**
  String get reportNetFlow;

  /// No description provided for @reportDynamicsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Income and expense dynamics for {period}'**
  String reportDynamicsSemantics(String period);

  /// No description provided for @reportSummaryError.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate the period summary'**
  String get reportSummaryError;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportTitle;

  /// No description provided for @exportShowCsvTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show CSV'**
  String get exportShowCsvTooltip;

  /// No description provided for @exportShowJsonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show JSON'**
  String get exportShowJsonTooltip;

  /// No description provided for @exportDescription.
  ///
  /// In en, this message translates to:
  /// **'Export includes accounts, categories, transactions, budgets, recurring rules and the currency reference. Amounts are exported in minor units without precision loss.'**
  String get exportDescription;

  /// No description provided for @exportPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing...'**
  String get exportPreparing;

  /// No description provided for @exportPrepareButton.
  ///
  /// In en, this message translates to:
  /// **'Prepare export'**
  String get exportPrepareButton;

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the export: {error}'**
  String exportError(String error);

  /// No description provided for @errorAmountEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get errorAmountEmpty;

  /// No description provided for @errorAmountTooManyDecimals.
  ///
  /// In en, this message translates to:
  /// **'Too many decimal places for this currency'**
  String get errorAmountTooManyDecimals;

  /// No description provided for @errorAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount: {input}'**
  String errorAmountInvalid(String input);

  /// No description provided for @errorTransactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transaction not found'**
  String get errorTransactionNotFound;

  /// No description provided for @errorTransferTargetNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Select a target account'**
  String get errorTransferTargetNotSelected;

  /// No description provided for @errorTransferSameAccount.
  ///
  /// In en, this message translates to:
  /// **'A transfer to the same account is not allowed'**
  String get errorTransferSameAccount;

  /// No description provided for @errorTransferTargetAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Target amount is missing'**
  String get errorTransferTargetAmountMissing;

  /// No description provided for @errorTransferTargetCurrencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Target currency does not match the account'**
  String get errorTransferTargetCurrencyMismatch;

  /// No description provided for @errorConversionRateRequired.
  ///
  /// In en, this message translates to:
  /// **'An exchange rate is required for conversion'**
  String get errorConversionRateRequired;

  /// No description provided for @errorNoRate.
  ///
  /// In en, this message translates to:
  /// **'No exchange rate {from} → {to}'**
  String errorNoRate(String from, String to);

  /// No description provided for @errorAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found'**
  String get errorAccountNotFound;

  /// No description provided for @errorLedgerAtLeastOnePosting.
  ///
  /// In en, this message translates to:
  /// **'A transaction needs at least one posting'**
  String get errorLedgerAtLeastOnePosting;

  /// No description provided for @errorLedgerPostingPositive.
  ///
  /// In en, this message translates to:
  /// **'Posting amount must be positive'**
  String get errorLedgerPostingPositive;

  /// No description provided for @errorLedgerIncomeExpenseSinglePosting.
  ///
  /// In en, this message translates to:
  /// **'Income and expense have exactly one posting'**
  String get errorLedgerIncomeExpenseSinglePosting;

  /// No description provided for @errorLedgerTransferTwoPostings.
  ///
  /// In en, this message translates to:
  /// **'A transfer has exactly two postings'**
  String get errorLedgerTransferTwoPostings;

  /// No description provided for @errorMoneyCurrencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Cannot add amounts in different currencies without conversion'**
  String get errorMoneyCurrencyMismatch;

  /// No description provided for @errorRateEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty exchange rate'**
  String get errorRateEmpty;

  /// No description provided for @errorRateTooPrecise.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate precision is too high'**
  String get errorRateTooPrecise;

  /// No description provided for @errorRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid exchange rate: {value}'**
  String errorRateInvalid(String value);

  /// No description provided for @errorRateCurrencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate currencies do not match the transaction'**
  String get errorRateCurrencyMismatch;

  /// No description provided for @errorRecurringTransferSourceMissing.
  ///
  /// In en, this message translates to:
  /// **'A recurring transfer needs a source account'**
  String get errorRecurringTransferSourceMissing;

  /// No description provided for @errorFinancialSpaceMissing.
  ///
  /// In en, this message translates to:
  /// **'Financial space is not created'**
  String get errorFinancialSpaceMissing;

  /// No description provided for @errorAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than zero'**
  String get errorAmountPositive;

  /// No description provided for @errorBudgetPeriodInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid budget period'**
  String get errorBudgetPeriodInvalid;

  /// No description provided for @errorBudgetNotFound.
  ///
  /// In en, this message translates to:
  /// **'Budget not found'**
  String get errorBudgetNotFound;

  /// No description provided for @chartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No data for the chart'**
  String get chartEmptyTitle;

  /// No description provided for @chartEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to show for the selected period.'**
  String get chartEmptyMessage;

  /// No description provided for @chartNotApplicableTitle.
  ///
  /// In en, this message translates to:
  /// **'Chart unavailable'**
  String get chartNotApplicableTitle;

  /// No description provided for @chartNotApplicableMessage.
  ///
  /// In en, this message translates to:
  /// **'This chart does not apply to the selected period.'**
  String get chartNotApplicableMessage;

  /// No description provided for @chartErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not build the chart'**
  String get chartErrorTitle;

  /// No description provided for @chartInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Chart data is invalid'**
  String get chartInvalidData;

  /// No description provided for @chartDonutNegativeValue.
  ///
  /// In en, this message translates to:
  /// **'The donut chart does not support negative values'**
  String get chartDonutNegativeValue;

  /// No description provided for @chartDonutMultipleSeries.
  ///
  /// In en, this message translates to:
  /// **'The donut chart shows a single series'**
  String get chartDonutMultipleSeries;

  /// No description provided for @chartBarSeriesLengthMismatch.
  ///
  /// In en, this message translates to:
  /// **'Bar series must have the same number of categories'**
  String get chartBarSeriesLengthMismatch;

  /// No description provided for @chartLoadingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading the chart'**
  String get chartLoadingSemantics;

  /// No description provided for @chartAxisAbbreviated.
  ///
  /// In en, this message translates to:
  /// **'{value}{suffix}'**
  String chartAxisAbbreviated(String value, String suffix);

  /// No description provided for @chartAxisSuffixThousand.
  ///
  /// In en, this message translates to:
  /// **'K'**
  String get chartAxisSuffixThousand;

  /// No description provided for @chartAxisSuffixMillion.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get chartAxisSuffixMillion;

  /// No description provided for @chartAxisSuffixBillion.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get chartAxisSuffixBillion;

  /// No description provided for @chartLegendLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} · {currency}'**
  String chartLegendLabel(String label, String currency);

  /// No description provided for @chartTooltipPoint.
  ///
  /// In en, this message translates to:
  /// **'{point}: {amount}'**
  String chartTooltipPoint(String point, String amount);

  /// No description provided for @chartTooltipSeries.
  ///
  /// In en, this message translates to:
  /// **'{series}: {amount}'**
  String chartTooltipSeries(String series, String amount);

  /// No description provided for @chartTooltipSeriesPoint.
  ///
  /// In en, this message translates to:
  /// **'{series} · {point}: {amount}'**
  String chartTooltipSeriesPoint(String series, String point, String amount);

  /// No description provided for @chartDonutTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {amount}'**
  String chartDonutTotal(String amount);

  /// No description provided for @chartSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Chart: {type}. {coverage}. {values}'**
  String chartSemanticsLabel(String type, String coverage, String values);

  /// No description provided for @chartSemanticsCoverage.
  ///
  /// In en, this message translates to:
  /// **'from {first} to {last}'**
  String chartSemanticsCoverage(String first, String last);

  /// No description provided for @chartSemanticsValue.
  ///
  /// In en, this message translates to:
  /// **'{series}, {point}: {amount}'**
  String chartSemanticsValue(String series, String point, String amount);

  /// No description provided for @chartSemanticsPoint.
  ///
  /// In en, this message translates to:
  /// **'Point {index}'**
  String chartSemanticsPoint(int index);

  /// No description provided for @chartSemanticsPointCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 point} other{{count} points}}'**
  String chartSemanticsPointCount(int count);

  /// No description provided for @chartTypeLine.
  ///
  /// In en, this message translates to:
  /// **'line'**
  String get chartTypeLine;

  /// No description provided for @chartTypeBar.
  ///
  /// In en, this message translates to:
  /// **'bar'**
  String get chartTypeBar;

  /// No description provided for @chartTypeDonut.
  ///
  /// In en, this message translates to:
  /// **'donut'**
  String get chartTypeDonut;

  /// No description provided for @chartTypeArea.
  ///
  /// In en, this message translates to:
  /// **'area'**
  String get chartTypeArea;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
