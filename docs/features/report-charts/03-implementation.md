---
feature: report-charts
round: 1
stage: implementation
status: approved
updated: 2026-12-01
---

# Реализация: Графики в Report

## Итог

Фича реализована по утверждённому дизайну. Добавлена доменная сущность
`DailyFlowBreakdown`, метод `AnalyticsService.dailyFlow(...)`, провайдер
`reportDynamicsProvider`, блоки графиков «Динамика» (line/area/bar) и
«Структура расходов» (donut) в `AnalyticsScreen`, новые ARB-ключи, тесты.
Схема Drift не менялась, `fl_chart` не импортируется вне
`lib/design_system/charts/internal/`.

## Сделано

- Создан `lib/features/analytics/domain/daily_flow_breakdown.dart`.
- Добавлен `AnalyticsService.dailyFlow(...)` с агрегацией по дням, конвертацией
  по справочным курсам, исключением переводов и операций без курса, учётом
  будущих дней и пустых дней.
- Добавлен `reportDynamicsProvider` в `report_providers.dart`.
- Переработан `AnalyticsScreen`: порядок блоков сводка → Динамика → структура
  расходов (Donut) → категории; переключатель типа динамики line/area/bar;
  маппинг в `ChartPoint`/`ChartSeries`/`ChartData`; выбор `ChartState`.
- Добавлены ключи локализации в `app_ru.arb` и `app_en.arb`, выполнен
  `flutter gen-l10n`.
- Добавлены тесты `daily_flow_test.dart` и `analytics_screen_charts_test.dart`.
- Обновлены существующие тесты Report под новый контракт.
- Обновлен `docs/design/screens/REPORT.md`.

## Файлы

- `lib/features/analytics/domain/daily_flow_breakdown.dart` (новый)
- `lib/features/analytics/domain/analytics_service.dart`
- `lib/features/analytics/application/report_providers.dart`
- `lib/features/analytics/presentation/analytics_screen.dart`
- `lib/l10n/app_ru.arb`, `lib/l10n/app_en.arb`
- `test/features/analytics/domain/daily_flow_test.dart` (новый)
- `test/features/analytics/presentation/analytics_screen_charts_test.dart` (новый)
- `test/features/analytics/presentation/analytics_screen_test.dart`
- `docs/design/screens/REPORT.md`

## Отклонения от дизайна

- В `dailyFlow` добавлен опциональный параметр `now` (по умолчанию
  `DateTime.now()`), чтобы корректно ограничивать будущие дни и сохранить
  тестируемость. Сигнатура дизайна расширена обратно совместимо.
- Счётчик неконвертированных операций не дублируется для графиков; одно
  общее предупреждение остаётся в `_CategoriesSection` и сводке.

## Проверки

- dart format . — выполнено, изменений нет после форматирования.
- flutter analyze — No issues found!
- flutter test — All tests passed! (169 tests)

## Регрессия прошлых критериев

| Критерий | Раунд | Статус |
| --- | --- | --- |
| Report показывает сводку и категории | 1 | проходит |
| Мультивалютность и предупреждения | 1 | проходит |
| Chart UI Kit состояния | 1 | проходит |

## Вопросы к пользователю

Нет.

## Риски

- `dailyFlow` использует `DateTime.now()` для ограничения будущих дней; при
  расхождении часовых поясов возможны пограничные смещения. Добавлен
  параметр `now` для переопределения.
- График с одной точкой не поддерживается Chart UI Kit (ограничение набора),
  поэтому динамика с единственным днём может вызвать ошибку набора; в реальных
  данных период содержит не менее двух дней.

## Что дальше

- При необходимости добавить golden-тесты и сравнение периодов в следующих
  раундах.

## Предлагаемое сообщение коммита

feat(report-charts): добавить графики динамики и структуры расходов в Report
