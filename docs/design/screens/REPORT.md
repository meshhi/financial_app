# Report

## 1. Статус

Экран **реализован в новом визуальном направлении**. Маршрут `/report`
открывает `AnalyticsScreen`, переведенный на `AppScaffold` и компоненты
дизайн-системы. Старый маршрут `/analytics` сохранен.

Текущий файл: `lib/features/analytics/presentation/analytics_screen.dart`.

## 2. Роль в навигации

- Вкладка `Report` в нижней навигации.
- Маршрут `/report` (старый `/analytics` сохранен).
- Переход из Home: ссылка `Details` в секции Your Money.

## 3. Визуальный контракт

```
AppScaffold
  Заголовок «Report» + AppPeriodSelector
  Сводка периода
    Income | Expenses | Net
  Расходы по категориям
    список с AppProgressBar и MoneyAmount
  Состояния: skeleton / empty / inline error
```

Правила:

- Фон — `background`, секции на `surface` через `AppCard`.
- Заголовки — `AppSectionHeader`, контент ограничен 760 dp через
  `AppConstrainedListView`.
- Период — `AppPeriodSelector`, значения согласованы с Home через
  `HomePeriod` и `homePeriodProvider` (`lib/features/home/home.dart`).
- Суммы — `MoneyAmount` / `formatMinor`, валюта отчета — `defaultCurrency`.
- Цвета категорий — из палитры дизайн-системы, не случайные.
- Переводы не попадают в доходы и расходы.
- Мультивалютные суммы приводятся через `AmountConverter`; при отсутствии
  курса показывается предупреждение, а не подмена данных.

## 4. Фактическая реализация

- Сводка берется из `homeSummaryProvider`, поэтому Report и Home показывают
  одинаковые доходы, расходы и сальдо за выбранный период.
- Расходы по категориям считает `AnalyticsService.expenseByCategory` через
  справочные курсы `AmountConverter`. Исторический курс операции не
  используется: он относится к исходной валюте.
- Операции без справочного курса не подменяются нулем; их количество
  показывается отдельным предупреждением.
- Прогресс категории — `AppProgressBar` с цветом из палитры.
- Загрузка — skeleton, пусто — `AppEmptyState`, ошибки — `AppInlineError`
  с повтором.

## 5. Отложено

- Блок «Динамика» в Report — отдельная задача под конкретный продуктовый
  график. Набор графиков (`AppChart`, `ChartLegend`) уже доступен в
  дизайн-системе (`docs/design/CHARTS.md`), но Report его пока не использует.
- История изменений категорий и сравнение периодов не входят в MVP.

## 6. Ограничения

- Новые метрики и бизнес-логика не добавляются без продуктового требования.
- Экран не дублирует расчеты Home: общие агрегаты выносятся в
  application-слой аналитики.
- Тесты покрывают агрегаты, исключение доходов и частичную конвертацию
  (`test/features/analytics/domain/analytics_service_test.dart`), а также
  состояния и локализацию экрана
  (`test/features/analytics/presentation/analytics_screen_test.dart`).
