// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Finance App';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonAdd => 'Добавить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonName => 'Название';

  @override
  String get commonNote => 'Примечание';

  @override
  String get commonCurrency => 'Валюта';

  @override
  String get commonCalculating => 'Расчет...';

  @override
  String get commonError => 'Ошибка';

  @override
  String commonErrorWithDetails(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get commonEmptyValue => '—';

  @override
  String get commonAddTransaction => 'Добавить операцию';

  @override
  String get commonSearch => 'Поиск';

  @override
  String get commonSearchEmpty => 'Ничего не найдено';

  @override
  String get offlineMessage => 'Нет подключения. Доступны локальные данные.';

  @override
  String get periodSelectTooltip => 'Выбрать период';

  @override
  String get navHome => 'Главная';

  @override
  String get navReport => 'Отчет';

  @override
  String get navPlan => 'План';

  @override
  String get navSettings => 'Настройки';

  @override
  String get languageSystem => 'Системный';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Темная';

  @override
  String get transactionKindIncome => 'Доход';

  @override
  String get transactionKindExpense => 'Расход';

  @override
  String get transactionKindTransfer => 'Перевод';

  @override
  String get accountTypeCash => 'Наличные';

  @override
  String get accountTypeBank => 'Банковский счет';

  @override
  String get accountTypeSavings => 'Накопительный счет';

  @override
  String get accountTypeCreditCard => 'Кредитная карта';

  @override
  String get accountTypeDebtOwedByMe => 'Долг';

  @override
  String get accountTypeDebtOwedToMe => 'Долг мне';

  @override
  String get accountTypeOther => 'Другой счет';

  @override
  String get homeCurrentBalance => 'Текущий баланс';

  @override
  String homeDeltaForPeriod(String amount) {
    return '$amount за период';
  }

  @override
  String get homeBalanceError => 'Не удалось рассчитать баланс';

  @override
  String homeUnconvertedWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Без курса: $count записи',
      many: 'Без курса: $count записей',
      few: 'Без курса: $count записи',
      one: 'Без курса: $count запись',
      zero: 'Нет курсов валют',
    );
    return '$_temp0';
  }

  @override
  String get homeNotificationsTooltip => 'Уведомления';

  @override
  String get homeProfileSemantic => 'Профиль';

  @override
  String get homeNotificationsEmpty => 'Уведомлений пока нет';

  @override
  String get homeAccountsExpandSaveError =>
      'Не удалось сохранить состояние раздела';

  @override
  String get homeYourMoneyTitle => 'Мои деньги';

  @override
  String get homeYourMoneyInfo => 'Доходы и расходы за выбранный период';

  @override
  String get homeDetailsAction => 'Подробнее';

  @override
  String get homeIncome => 'Доходы';

  @override
  String get homeExpenses => 'Расходы';

  @override
  String get homeSummaryError => 'Не удалось рассчитать доходы и расходы';

  @override
  String get homeSummaryErrorDetails => 'Проверьте данные и повторите попытку.';

  @override
  String get homeActiveAccountsTitle => 'Активные счета';

  @override
  String get homeAccountsError => 'Не удалось загрузить счета';

  @override
  String get homeAccountsErrorDetails =>
      'Данные остаются локально, попробуйте еще раз.';

  @override
  String get homeAccountsEmptyTitle => 'Счетов пока нет';

  @override
  String get homeAccountsEmptyMessage =>
      'Добавьте первый счет, чтобы видеть остатки.';

  @override
  String get homeAddAccountAction => 'Добавить счет';

  @override
  String get homeAllAccountsAction => 'Все счета';

  @override
  String accountTypeCurrencySubtitle(String type, String currency) {
    return '$type · $currency';
  }

  @override
  String get homeTransactionsTitle => 'Операции';

  @override
  String get homeTransactionsError => 'Не удалось загрузить операции';

  @override
  String get homeTransactionsErrorDetails =>
      'Повторите попытку, данные хранятся локально.';

  @override
  String get homeTransactionsEmptyMessage =>
      'Добавьте доход или расход, чтобы увидеть историю.';

  @override
  String get homeAddTransactionAction => 'Добавить операцию';

  @override
  String get homeAllTransactionsAction => 'Все операции';

  @override
  String get dateToday => 'Сегодня';

  @override
  String get dateYesterday => 'Вчера';

  @override
  String get addSheetTitle => 'Новая операция';

  @override
  String get addSheetSubtitle => 'Выберите, что хотите добавить';

  @override
  String get addSheetIncomeSubtitle => 'Поступление на счет';

  @override
  String get addSheetExpenseSubtitle => 'Списание со счета';

  @override
  String get addSheetTransferSubtitle => 'Между своими счетами';

  @override
  String get accountsTitle => 'Счета';

  @override
  String get accountsLoadError => 'Не удалось загрузить счета';

  @override
  String get accountsEmptyMessage => 'Пока нет счетов. Добавьте первый счет.';

  @override
  String get accountNewTitle => 'Новый счет';

  @override
  String get accountEditTitle => 'Редактирование счета';

  @override
  String get accountDetailsTitle => 'Детали счета';

  @override
  String get accountNotFound => 'Счет не найден';

  @override
  String get accountNameRequired => 'Введите название счета';

  @override
  String get accountTypeLabel => 'Тип счета';

  @override
  String get accountInitialBalanceLabel => 'Начальный остаток';

  @override
  String get accountDebtAmountLabel => 'Сумма долга';

  @override
  String get transactionsTitle => 'Операции';

  @override
  String get transactionsLoadError => 'Не удалось загрузить операции';

  @override
  String get transactionsEmpty => 'Операций пока нет';

  @override
  String get transactionNewTitle => 'Новая операция';

  @override
  String get transactionEditTitle => 'Редактирование операции';

  @override
  String get transactionKindLabel => 'Тип операции';

  @override
  String get accountLabel => 'Счет';

  @override
  String get accountTargetLabel => 'Счет получателя';

  @override
  String transactionAmountLabel(String currency) {
    return 'Сумма, $currency';
  }

  @override
  String transactionTargetAmountLabel(String currency) {
    return 'Сумма получателя, $currency';
  }

  @override
  String get categoryLabel => 'Категория';

  @override
  String get categoryNone => 'Без категории';

  @override
  String transactionDateLabel(String date) {
    return 'Дата: $date';
  }

  @override
  String get transactionSelectAccount => 'Выберите счет';

  @override
  String get transactionSelectTargetAccount => 'Выберите счет получателя';

  @override
  String get overviewTitle => 'Обзор';

  @override
  String get overviewQuickActionsTitle => 'Быстрые действия';

  @override
  String get overviewBalancesByCurrencyTitle => 'Остатки по валютам';

  @override
  String get overviewEmptyBalances =>
      'Добавьте счет, чтобы увидеть финансовую картину';

  @override
  String get categoriesTitle => 'Категории';

  @override
  String get categoriesLoadError => 'Не удалось загрузить категории';

  @override
  String get categoriesEmpty => 'Категорий пока нет';

  @override
  String get categoryNewTitle => 'Новая категория';

  @override
  String get categoryNameRequired => 'Введите название категории';

  @override
  String get budgetsTitle => 'Бюджеты';

  @override
  String budgetsEmptyForMonth(String month) {
    return 'Бюджетов на $month нет';
  }

  @override
  String get budgetAllExpenses => 'Все расходы';

  @override
  String budgetSpentOf(String spent, String limit) {
    return 'Потрачено $spent из $limit';
  }

  @override
  String get budgetNewTitle => 'Новый бюджет';

  @override
  String budgetLimitLabel(String currency) {
    return 'Лимит, $currency';
  }

  @override
  String get planSummaryTitle => 'Сводка бюджета';

  @override
  String get planLimit => 'Лимит';

  @override
  String get planSpent => 'Потрачено';

  @override
  String get planRemaining => 'Остаток';

  @override
  String get planAllCategories => 'Все категории';

  @override
  String get planAddBudget => 'Добавить бюджет';

  @override
  String get planBudgetsError => 'Не удалось загрузить бюджеты';

  @override
  String get planSummaryError => 'Не удалось рассчитать сводку бюджета';

  @override
  String get planNoBudgets => 'Бюджетов за выбранный период нет';

  @override
  String get planStatusNormal => 'В пределах лимита';

  @override
  String get planStatusNear => 'Почти исчерпан';

  @override
  String get planStatusExceeded => 'Лимит превышен';

  @override
  String get recurringTitle => 'Регулярные операции';

  @override
  String get recurringMaterializeTooltip => 'Создать просроченные операции';

  @override
  String recurringCreatedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Создано $count операции',
      many: 'Создано $count операций',
      few: 'Создано $count операции',
      one: 'Создана $count операция',
      zero: 'Операции не созданы',
    );
    return '$_temp0';
  }

  @override
  String get recurringLoadError => 'Не удалось загрузить регулярные операции';

  @override
  String get recurringEmpty => 'Регулярных операций пока нет';

  @override
  String recurringRuleTitlePattern(String kind, String amount) {
    return '$kind: $amount';
  }

  @override
  String recurringNextDay(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Каждые $count дня, следующий: $date',
      many: 'Каждые $count дней, следующий: $date',
      few: 'Каждые $count дня, следующий: $date',
      one: 'Каждый день, следующий: $date',
    );
    return '$_temp0';
  }

  @override
  String recurringNextMonth(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Каждые $count месяца, следующий: $date',
      many: 'Каждые $count месяцев, следующий: $date',
      few: 'Каждые $count месяца, следующий: $date',
      one: 'Каждый месяц, следующий: $date',
    );
    return '$_temp0';
  }

  @override
  String get recurringNewRuleTitle => 'Новое правило';

  @override
  String recurringAmountLabel(String currency) {
    return 'Сумма, $currency';
  }

  @override
  String get recurringIntervalLabel => 'Интервал';

  @override
  String get recurringUnitDay => 'день';

  @override
  String get recurringUnitMonth => 'месяц';

  @override
  String get recurringUnitDays => 'дней';

  @override
  String get recurringUnitMonths => 'месяцев';

  @override
  String get recurringAutoNote => 'Регулярная операция';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsGeneralSection => 'Основное';

  @override
  String get settingsDefaultCurrencyLabel => 'Валюта по умолчанию';

  @override
  String get settingsThemeLabel => 'Тема';

  @override
  String get settingsLanguageLabel => 'Язык';

  @override
  String get settingsDirectoriesSection => 'Справочники';

  @override
  String get settingsAboutSection => 'О приложении';

  @override
  String get settingsVersion => 'Версия';

  @override
  String get settingsLicenses => 'Лицензии';

  @override
  String get settingsLicensesValue => 'Компоненты с открытым исходным кодом';

  @override
  String get settingsSavedSnackbar => 'Настройки сохранены';

  @override
  String get settingsLoadError => 'Не удалось загрузить настройки';

  @override
  String get settingsSaveError => 'Не удалось сохранить настройки';

  @override
  String get analyticsTitle => 'Аналитика';

  @override
  String get analyticsNoExpenses => 'Нет расходов за текущий месяц';

  @override
  String get reportSummaryTitle => 'Сводка за период';

  @override
  String get reportNet => 'Итого';

  @override
  String get reportCategoriesTitle => 'Расходы по категориям';

  @override
  String get reportNoExpenses => 'Нет расходов за выбранный период';

  @override
  String get reportExpensesError =>
      'Не удалось загрузить расходы по категориям';

  @override
  String get reportDynamicsTitle => 'Динамика';

  @override
  String get reportExpensesStructureTitle => 'Структура расходов';

  @override
  String get reportDynamicsError => 'Не удалось построить динамику';

  @override
  String get reportNetFlow => 'Чистый поток';

  @override
  String reportDynamicsSemantics(String period) {
    return 'Динамика доходов и расходов за $period';
  }

  @override
  String get reportSummaryError => 'Не удалось рассчитать сводку за период';

  @override
  String get exportTitle => 'Экспорт данных';

  @override
  String get exportShowCsvTooltip => 'Показать CSV';

  @override
  String get exportShowJsonTooltip => 'Показать JSON';

  @override
  String get exportDescription =>
      'Экспорт включает счета, категории, операции, бюджеты, регулярные правила и справочник валют. Денежные суммы выгружаются в минимальных денежных единицах без потери точности.';

  @override
  String get exportPreparing => 'Подготовка...';

  @override
  String get exportPrepareButton => 'Подготовить выгрузку';

  @override
  String exportError(String error) {
    return 'Не удалось подготовить выгрузку: $error';
  }

  @override
  String get errorAmountEmpty => 'Введите сумму';

  @override
  String get errorAmountTooManyDecimals =>
      'Слишком много знаков после запятой для валюты';

  @override
  String errorAmountInvalid(String input) {
    return 'Некорректная сумма: $input';
  }

  @override
  String get errorTransactionNotFound => 'Операция не найдена';

  @override
  String get errorTransferTargetNotSelected =>
      'Для перевода не выбран счет получателя';

  @override
  String get errorTransferSameAccount =>
      'Перевод между одним и тем же счетом запрещен';

  @override
  String get errorTransferTargetAmountMissing =>
      'Не указана сумма на счете получателя';

  @override
  String get errorTransferTargetCurrencyMismatch =>
      'Валюта получателя не совпадает с валютой счета';

  @override
  String get errorConversionRateRequired =>
      'Для конвертации необходимо указать курс';

  @override
  String errorNoRate(String from, String to) {
    return 'Нет курса $from → $to';
  }

  @override
  String get errorAccountNotFound => 'Счет не найден';

  @override
  String get errorLedgerAtLeastOnePosting =>
      'У операции должна быть хотя бы одна проводка';

  @override
  String get errorLedgerPostingPositive =>
      'Сумма проводки должна быть положительной';

  @override
  String get errorLedgerIncomeExpenseSinglePosting =>
      'Доход и расход имеют ровно одну проводку';

  @override
  String get errorLedgerTransferTwoPostings =>
      'Перевод имеет ровно две проводки';

  @override
  String get errorMoneyCurrencyMismatch =>
      'Нельзя складывать суммы в разных валютах без конвертации';

  @override
  String get errorRateEmpty => 'Пустое значение курса';

  @override
  String get errorRateTooPrecise => 'Слишком высокая точность курса';

  @override
  String errorRateInvalid(String value) {
    return 'Некорректное значение курса: $value';
  }

  @override
  String get errorRateCurrencyMismatch =>
      'Курс не соответствует валютам операции';

  @override
  String get errorRecurringTransferSourceMissing =>
      'У правила перевода не указан счет источник';

  @override
  String get errorFinancialSpaceMissing => 'Финансовое пространство не создано';

  @override
  String get errorAmountPositive => 'Сумма должна быть больше нуля';

  @override
  String get errorBudgetPeriodInvalid => 'Некорректный период бюджета';

  @override
  String get errorBudgetNotFound => 'Бюджет не найден';

  @override
  String get chartEmptyTitle => 'Нет данных для графика';

  @override
  String get chartEmptyMessage => 'За выбранный период нечего показать.';

  @override
  String get chartNotApplicableTitle => 'График недоступен';

  @override
  String get chartNotApplicableMessage =>
      'Для этого периода график не применяется.';

  @override
  String get chartErrorTitle => 'Не удалось построить график';

  @override
  String get chartInvalidData => 'Данные графика некорректны';

  @override
  String get chartDonutNegativeValue =>
      'Donut не поддерживает отрицательные значения';

  @override
  String get chartDonutMultipleSeries => 'Donut показывает одну серию';

  @override
  String get chartBarSeriesLengthMismatch =>
      'Серии Bar должны содержать одинаковое число категорий';

  @override
  String get chartLoadingSemantics => 'Загрузка графика';

  @override
  String chartAxisAbbreviated(String value, String suffix) {
    return '$value $suffix';
  }

  @override
  String get chartAxisSuffixThousand => 'тыс.';

  @override
  String get chartAxisSuffixMillion => 'млн';

  @override
  String get chartAxisSuffixBillion => 'млрд';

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
    return 'Всего: $amount';
  }

  @override
  String chartSemanticsLabel(String type, String coverage, String values) {
    return 'График: $type. $coverage. $values';
  }

  @override
  String chartSemanticsCoverage(String first, String last) {
    return 'с $first по $last';
  }

  @override
  String chartSemanticsValue(String series, String point, String amount) {
    return '$series, $point: $amount';
  }

  @override
  String chartSemanticsPoint(int index) {
    return 'Точка $index';
  }

  @override
  String chartSemanticsPointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count точки',
      many: '$count точек',
      few: '$count точки',
      one: '1 точка',
    );
    return '$_temp0';
  }

  @override
  String get chartTypeLine => 'линейный';

  @override
  String get chartTypeBar => 'столбчатый';

  @override
  String get chartTypeDonut => 'кольцевой';

  @override
  String get chartTypeArea => 'площадной';
}
