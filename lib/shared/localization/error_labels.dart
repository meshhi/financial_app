import 'package:finance_app/core/domain/finance_failure.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:finance_app/shared/formatters/money_formatter.dart';

/// Преобразует сообщения доменных исключений в ресурсы интерфейса.
///
/// Домен сохраняет технические сообщения для логов; пользователю показывается
/// локализованный текст по известному коду или шаблону сообщения.
String localizedError(Object error, AppLocalizations l10n) {
  final message = switch (error) {
    FinanceFailure failure => failure.message,
    AmountParseException exception => exception.message(l10n),
    FormatException exception => exception.message,
    _ => error.toString(),
  };

  final rateMatch = RegExp(r'^Некорректное значение курса: (.+)$')
      .firstMatch(message);
  if (rateMatch != null) {
    return l10n.errorRateInvalid(rateMatch.group(1)!);
  }
  final noRateMatch = RegExp(r'^Нет курса (\w+) → (\w+) для суммы')
      .firstMatch(message);
  if (noRateMatch != null) {
    return l10n.errorNoRate(noRateMatch.group(1)!, noRateMatch.group(2)!);
  }
  if (message.startsWith('Счет не найден:')) {
    return l10n.errorAccountNotFound;
  }

  return switch (message) {
    'Введите сумму' => l10n.errorAmountEmpty,
    'Слишком много знаков после запятой для валюты' =>
      l10n.errorAmountTooManyDecimals,
    'Пустое значение курса' => l10n.errorRateEmpty,
    'Слишком высокая точность курса' => l10n.errorRateTooPrecise,
    'Курс не соответствует валютам операции' => l10n.errorRateCurrencyMismatch,
    'Операция не найдена' => l10n.errorTransactionNotFound,
    'Для перевода не выбран счет получателя' =>
      l10n.errorTransferTargetNotSelected,
    'Перевод между одним и тем же счетом запрещен' =>
      l10n.errorTransferSameAccount,
    'Не указана сумма на счете получателя' =>
      l10n.errorTransferTargetAmountMissing,
    'Валюта получателя не совпадает с валютой счета' =>
      l10n.errorTransferTargetCurrencyMismatch,
    'Для конвертации необходимо указать курс' =>
      l10n.errorConversionRateRequired,
    'У операции должна быть хотя бы одна проводка' =>
      l10n.errorLedgerAtLeastOnePosting,
    'Сумма проводки должна быть положительной' =>
      l10n.errorLedgerPostingPositive,
    'Доход и расход имеют ровно одну проводку' =>
      l10n.errorLedgerIncomeExpenseSinglePosting,
    'Перевод имеет ровно две проводки' => l10n.errorLedgerTransferTwoPostings,
    'Нельзя складывать суммы в разных валютах без конвертации' =>
      l10n.errorMoneyCurrencyMismatch,
    'У правила перевода не указан счет источник' =>
      l10n.errorRecurringTransferSourceMissing,
    'Financial space is not created' => l10n.errorFinancialSpaceMissing,
    'Некорректный период бюджета' => l10n.errorBudgetPeriodInvalid,
    'Бюджет не найден' => l10n.errorBudgetNotFound,
    _ => l10n.commonErrorWithDetails(message),
  };
}
