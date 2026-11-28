# Plan

## 1. Статус

Экран **реализован в новом визуальном направлении**. Маршрут `/plan`
открывает `BudgetsScreen`, переведенный на `AppScaffold` и компоненты
дизайн-системы. Старый маршрут `/budgets` сохранен.

Текущий файл: `lib/features/budgets/presentation/budgets_screen.dart`.

## 2. Роль в навигации

- Вкладка `Plan` в нижней навигации.
- Маршрут `/plan` (старый `/budgets` сохранен).
- Ссылка из Settings «Бюджеты» ведет на `/budgets`.

## 3. Визуальный контракт

```
AppScaffold
  Заголовок «Plan» + переключатель месяца
  Сводка бюджета
    общий лимит, потрачено, остаток
    AppCircularProgress или AppProgressBar
  Бюджеты по категориям
    AppCard: категория, потрачено / лимит, прогресс, статус
  Действие «Добавить бюджет»
  Состояния: skeleton / empty / inline error
```

Правила:

- Прогресс — `AppProgressBar` (в строке) или `AppCircularProgress` (в сводке).
- Превышение лимита — `expense`/`expenseText`, приближение к лимиту —
  `orange`, норма — `primary` или `income`.
- Суммы — `MoneyAmount`, валюта бюджета хранится в самом бюджете.
- Категории без названия показываются как «Все категории», а не ID.
- Месяц — единый контроллер, не дублирующий `HomePeriod`.

## 4. Фактическая реализация

- `currentMonthProvider` вычисляет месяц из общего `homePeriodProvider`,
  поэтому Home, Report и Plan показывают один и тот же период. Между
  запусками период не сохраняется.
- `PlanSummaryService` получает названия категорий через `categoriesProvider`,
  статусы через `BudgetProgressX` и приводит лимит/потрачено/остаток к
  `defaultCurrency` через справочные курсы `AmountConverter`.
- Пороги: 80% — `orange` (`planStatusNear`), 100% и выше — `expense`
  (`planStatusExceeded`). Нулевой лимит не делит на ноль.
- При отсутствии курса бюджет не участвует в общей сумме, строка получает
  предупреждение, а сумма не подменяется нулем.
- Загрузка — skeleton, пусто — `AppEmptyState`, ошибки — `AppInlineError`
  с повтором.
- Добавление бюджета — `AppBottomSheet` с полем суммы и поисковым выбором
  категории через `AppSearchablePicker`.

## 5. Ограничения

- Сложные правила бюджетирования (перенос остатка, периоды, общие бюджеты
  семьи) не входят в MVP.
- Экран не меняет финансовую модель и не создает новых таблиц без ADR.
- Тесты: `test/features/budgets/domain/budget_progress_test.dart`,
  `test/features/budgets/application/plan_summary_service_test.dart` и
  `test/features/budgets/presentation/budgets_screen_test.dart`.
