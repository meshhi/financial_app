import 'package:finance_app/core/domain/account_role.dart';
import 'package:finance_app/core/domain/recurring.dart';
import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:finance_app/l10n/app_localizations.dart';

/// Подписи доменных перечислений в пользовательском интерфейсе.
///
/// Домен сохраняет технические `label` для логов; здесь они сопоставляются
/// с ресурсами ARB и не зависят от `BuildContext`.
extension AppLabels on AppLocalizations {
  String transactionKind(TransactionKind kind) => switch (kind) {
    TransactionKind.income => transactionKindIncome,
    TransactionKind.expense => transactionKindExpense,
    TransactionKind.transfer => transactionKindTransfer,
  };

  String accountType(AccountType type) => switch (type) {
    AccountType.cash => accountTypeCash,
    AccountType.bank => accountTypeBank,
    AccountType.savings => accountTypeSavings,
    AccountType.creditCard => accountTypeCreditCard,
    AccountType.debtOwedByMe => accountTypeDebtOwedByMe,
    AccountType.debtOwedToMe => accountTypeDebtOwedToMe,
    AccountType.other => accountTypeOther,
  };

  String themeMode(ThemeModeSetting mode) => switch (mode) {
    ThemeModeSetting.system => themeSystem,
    ThemeModeSetting.light => themeLight,
    ThemeModeSetting.dark => themeDark,
  };

  String recurringUnit(RecurringIntervalUnit unit) => switch (unit) {
    RecurringIntervalUnit.day => recurringUnitDay,
    RecurringIntervalUnit.month => recurringUnitMonth,
  };
}
