import 'package:material_ui/material_ui.dart';

import '../../core/domain/account_role.dart';
import '../../design_system/tokens/app_colors.dart';

/// Иконка типа счета, общая для Home и справочника счетов.
IconData accountIcon(AccountType type) => switch (type) {
  AccountType.cash => Icons.payments_rounded,
  AccountType.bank => Icons.account_balance_rounded,
  AccountType.savings => Icons.savings_rounded,
  AccountType.creditCard => Icons.credit_card_rounded,
  AccountType.debtOwedByMe => Icons.receipt_long_rounded,
  AccountType.debtOwedToMe => Icons.handshake_rounded,
  AccountType.other => Icons.account_balance_wallet_rounded,
};

/// Акцент типа счета из палитры дизайн-системы.
Color accountColor(AppThemeColors colors, AccountType type) => switch (type) {
  AccountType.savings => colors.income,
  AccountType.creditCard || AccountType.debtOwedByMe => colors.expense,
  AccountType.cash => colors.blue,
  AccountType.debtOwedToMe => colors.orange,
  _ => colors.primary,
};
