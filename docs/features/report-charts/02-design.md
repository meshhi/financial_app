---
feature: report-charts
round: 1
stage: design
status: approved
updated: 2026-12-01
---

# Дизайн: Графики в Report

## 1. Затрагиваемые модули и слои

| Слой | Что меняется |
| --- | --- |
| domain | Новая сущность `DailyFlowBreakdown` (дата, агрегаты дохода/расхода/чистого потока в минимальных единицах, код валюты). `Money`, `MoneyFormatter`, `AmountConverter` и финансовая модель не меняются. |
| data | Без изменений: новых таблиц, DAO, репозиториев и миграций нет; `lib/core/database/` не затрагивается. |
| application | `AnalyticsService.dailyFlow(...)` — агрегация по дням месяца с конвертацией по справочным курсам; `reportDynamicsProvider` в `report_providers.dart`; переиспользование `reportExpensesProvider` для Donut; `homePeriodProvider` остаётся общим источником периода; счётчик неконвертированных операций — общий (`ExpenseBreakdown.unconvertedCount`). |
| presentation | `AnalyticsScreen` получает блоки «Динамика» и структуры расходов (Donut), маппит данные application-слоя в `ChartPoint`/`ChartSeries`/`ChartData`, переключает тип динамики (line/area/bar), выбирает `ChartState`. |

### 1.1. Границы

- Графики не читают Drift, репозитории и провайдеры напрямую; экран получает подготовленные данные от application/domain-слоя аналитики.
- Схема Drift, миграции и `schemaVersion` не меняются.
- `package:fl_chart` по-прежнему импортируется только в `lib/design_system/charts/internal/`.
- `lib/app/router.dart` и `lib/app/di.dart` не меняются.

## 2. Модель данных

### 2.1. Новая доменная сущность

`DailyFlowBreakdown` (файл `lib/features/analytics/domain/daily_flow_breakdown.dart`):

- `date` — `DateTime` (день периода).
- `incomeMinor` — `BigInt` минимальных денежных единиц.
- `expenseMinor` — `BigInt` минимальных денежных единиц (расходы положительны).
- `netMinor` — `BigInt` (доход минус расход за день; может быть отрицательным).
- `currencyCode` — `String` (код валюты отчёта).

### 2.2. Схема Drift

- Новых таблиц и полей нет.
- Версия схемы Drift: без изменений.
- Миграция: не требуется; `lib/core/database/` не затрагивается.

## 3. Репозитории, сервисы, провайдеры

### 3.1. `AnalyticsService.dailyFlow(...)`

- Расположение: `lib/features/analytics/domain/analytics_service.dart`.
- Сигнатура (предварительная): `Future<List<DailyFlowBreakdown>> dailyFlow({required String spaceId, required DateTime from, required DateTime to, required String currencyCode})`.
- Агрегирует операции видов `income` и `expense` по дням выбранного месяца; переводы исключаются.
- Доходы и расходы считаются отдельно суммой `BigInt` по операциям дня.
- Приведение к валюте отчёта — по справочным курсам через `AmountConverter` (исторический курс операции не применяется, ADR-007).
- Операция без справочного курса не подменяется нулём: исключается из числовых серий и увеличивает общий счётчик неконвертированных операций (через `ExpenseBreakdown.unconvertedCount` / общий механизм Report).
- Пустые дни с хотя бы одной операцией за период показываются нулём; для текущего месяца включаются только дни `1..сегодня`, для прошлого — все дни месяца; будущие дни не включаются.

### 3.2. Провайдеры

- `reportDynamicsProvider` — новый провайдер в `lib/features/analytics/application/report_providers.dart`; агрегирует динамику за период `homePeriodProvider` в валюте `settings.defaultCurrency`, переиспользует `analyticsServiceProvider`.
- `reportExpensesProvider` — остаётся источником структуры расходов для Donut (без изменений контракта).
- `homePeriodProvider` — общий период Report, отдельного состояния периода не вводится.
- Счётчик неконвертированных операций — один общий для Report, графики не дублируют подсчёт.

### 3.3. Зависимости

- Новых зависимостей нет; `lib/app/di.dart` не меняется.

## 4. Список файлов

### Создать

- `lib/features/analytics/domain/daily_flow_breakdown.dart` — доменная сущность `DailyFlowBreakdown`.

### Изменить

- `lib/features/analytics/domain/analytics_service.dart` — добавить `dailyFlow(...)`.
- `lib/features/analytics/application/report_providers.dart` — добавить `reportDynamicsProvider`.
- `lib/features/analytics/presentation/analytics_screen.dart` — добавить блоки графиков, маппинг в `ChartPoint`/`ChartSeries`/`ChartData`, переключатель типа динамики, выбор `ChartState`.
- `lib/l10n/app_ru.arb` — новые ключи локализации.
- `lib/l10n/app_en.arb` — те же ключи.

### Тесты (создать/изменить)

- `test/features/analytics/domain/daily_flow_test.dart` — unit-тесты `dailyFlow` (агрегация по дням, переводы, пустые/будущие дни, мультивалютность).
- `test/features/analytics/presentation/analytics_screen_charts_test.dart` — widget-тесты состояний графиков и мультивалютности.

## 5. Навигация и DI

- Маршруты не меняются; `lib/app/router.dart` не затрагивается.
- Новых зависимостей и регистраций в `lib/app/di.dart` нет.

## 6. Локализация

Новые ключи добавляются одновременно в `app_ru.arb` и `app_en.arb`:

| Ключ | ru | en |
| --- | --- | --- |
| `reportDynamicsTitle` | Динамика | Dynamics |
| `reportExpensesStructureTitle` | Структура расходов | Expenses structure |
| `reportDynamicsError` | Не удалось построить динамику | Could not build dynamics |
| `reportNetFlow` | Чистый поток | Net flow |
| `reportDynamicsSemantics` | Динамика доходов и расходов за {period} | Income and expense dynamics for {period} |

После добавления выполняется `flutter gen-l10n`; сгенерированные файлы не редактируются вручную.

## 7. План тестов

- **Unit:** `dailyFlow` — агрегация по дням месяца, исключение переводов, отдельные агрегаты income/expense/net, нулевые и будущие дни, конвертация по справочным курсам, исключение операций без курса и увеличение счётчика неконвертированных.
- **Widget:** состояния `loading`, `empty`, `error` (с `onRetry`) и `data` для обоих графиков на `AnalyticsScreen`; переключатель типа динамики не меняет данные.
- **Мультивалютность:** операции приводятся к валюте отчёта по справочным курсам; операции без курса не подменяются нулём; одно общее предупреждение Report.
- Существующие тесты Report должны остаться зелёными или быть обновлены под новый контракт экрана.

## 8. Риски и откат

| Риск | Вероятность | Откат |
| --- | --- | --- |
| Агрегация по дням может расходиться с `homeSummaryProvider` по суммам | средняя | Проверка равенства сумм в unit-тестах; при расхождении выровнять правила (доходы/расходы положительны, переводы исключены). |
| Маппинг в Chart-модели может нарушить контракт набора (Donut: одна серия, неотрицательные значения) | средняя | Валидация перед передачей в `AppChart`; при нарушении — состояние `ChartState.empty`/ошибка без падения. |
| Общее предупреждение о неконвертированных операциях может дублироваться | низкая | Использовать один источник `ExpenseBreakdown.unconvertedCount`; графики не подсчитывают отдельно. |
| Регрессия существующих тестов Report | средняя | Обновить тесты под новый контракт экрана; откатить изменения экрана при необходимости. |

Откат целиком: удалить `daily_flow_breakdown.dart`, откатить изменения `AnalyticsService`, `report_providers.dart`, `AnalyticsScreen` и ARB-ключей; выполнить `flutter gen-l10n`. Схема БД и данные пользователя не затрагиваются.

## 9. Открытые вопросы

Вопросов нет.
