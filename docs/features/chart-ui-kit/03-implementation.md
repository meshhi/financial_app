---
feature: chart-ui-kit
round: 1
stage: implementation
status: approved
updated: 2026-12-01
---

# Реализация: Chart UI Kit

## 1. Что сделано

- Добавлена зависимость `fl_chart: ^1.3.2`; `flutter pub get` обновил
  `pubspec.lock` (`fl_chart 1.3.2`, транзитивный `equatable 3.0.0`).
- Создан набор в `lib/design_system/charts/` по структуре §1.1 дизайна:
  модели и валидация, шесть состояний, палитра/движение/геометрия, ось и
  сокращения, фасад `AppChart`, легенда и внутренние адаптеры `fl_chart`.
- `package:fl_chart` импортируется только из `charts/internal/*.dart`; это
  закреплено тестом `chart_library_isolation_test.dart`.
- Деньги остаются в `BigInt` минимальных единиц; в `double` переводится только
  геометрическое отношение `0..1` (`2^20` фиксированных шагов). Точные суммы
  выводятся существующим `formatMinor`.
- Реализованы Line, Area, Bar (группированные столбцы) и Donut (доли, центр,
  hit-test). Встроенные touch-обработчики `fl_chart` отключены: tooltip и
  выделение рисует набор.
- Жесты: `TapGestureRecognizer` + `HorizontalDragGestureRecognizer` без pan,
  поэтому вертикальный жест прокручивает родительский `Scrollable`. Disabled не
  монтирует слой жестов.
- Анимация появления и смены данных — 200 мс, `Curves.easeOut`;
  `Duration.zero` при `MediaQuery.disableAnimationsOf`.
- Добавлены 28 ключей `chart*` с `@`-метаданными в `app_en.arb` и `app_ru.arb`,
  выполнен `flutter gen-l10n`.
- Создана демонстрация `lib/development/charts/` без маршрута; в `lib/app/` она
  не импортируется.
- Синхронизирована документация: новый `docs/design/CHARTS.md` и правки
  `COMPONENTS.md`, `DESIGN_SYSTEM.md`, `screens/REPORT.md`, `docs/TESTING.md`,
  `ANIMATIONS.md`, `COLOR_SYSTEM.md`.

## 2. Файлы

Созданы — дизайн-система:

- `lib/design_system/charts/chart_models.dart`
- `lib/design_system/charts/chart_state.dart`
- `lib/design_system/charts/chart_style.dart`
- `lib/design_system/charts/chart_axis.dart`
- `lib/design_system/charts/app_chart.dart`
- `lib/design_system/charts/chart_legend.dart`
- `lib/design_system/charts/internal/chart_gesture_layer.dart`
- `lib/design_system/charts/internal/chart_line_body.dart`
- `lib/design_system/charts/internal/chart_bar_body.dart`
- `lib/design_system/charts/internal/chart_donut_body.dart`

Созданы — демонстрация:

- `lib/development/charts/chart_gallery.dart`
- `lib/development/charts/chart_gallery_samples.dart`

Созданы — тесты:

- `test/design_system/charts/chart_axis_test.dart`
- `test/design_system/charts/chart_scale_test.dart`
- `test/design_system/charts/chart_models_test.dart`
- `test/design_system/charts/chart_style_test.dart`
- `test/design_system/charts/app_chart_states_test.dart`
- `test/design_system/charts/app_chart_interaction_test.dart`
- `test/design_system/charts/app_chart_layout_test.dart`
- `test/design_system/charts/app_chart_motion_test.dart`
- `test/design_system/charts/chart_library_isolation_test.dart`

Созданы — документация:

- `docs/design/CHARTS.md`

Изменены:

- `pubspec.yaml`, `pubspec.lock`
- `lib/design_system/design_system.dart`
- `lib/l10n/app_en.arb`, `lib/l10n/app_ru.arb`
- `lib/l10n/app_localizations.dart`, `lib/l10n/app_localizations_en.dart`,
  `lib/l10n/app_localizations_ru.dart` (только через `flutter gen-l10n`)
- `docs/design/COMPONENTS.md`, `docs/design/DESIGN_SYSTEM.md`,
  `docs/design/screens/REPORT.md`, `docs/design/ANIMATIONS.md`,
  `docs/design/COLOR_SYSTEM.md`, `docs/TESTING.md`

## 3. Отклонения от дизайна

- Ключ `chartTooltipSeries` добавлен в оба ARB по таблице §6, но код его не
  использует: одиночная серия показывает `chartTooltipPoint`, несколько серий —
  `chartTooltipSeriesPoint`. Ключ оставлен как часть согласованной таблицы
  локализации.
- `docs/DECISIONS.md` не изменялся: ADR-011 уже содержит принятое решение и
  ссылки на обновляемые разделы, а роль разработчика запрещает правку журнала
  решений. Содержимое ADR-011 и ADR-007 согласовано с реализацией.
- Оценка высоты tooltip для позиционирования (`_TooltipCard.estimatedHeight`)
  использует типографическую шкалу (`AppSpacing.lg` на строку). Это внутренняя
  деталь реализации, публичный контракт и дизайн не меняются.

## 4. Проверки

| Команда | Результат |
| --- | --- |
| `flutter pub get` | выполнено; добавлен `fl_chart 1.3.2`, `equatable 3.0.0` |
| `flutter gen-l10n` | выполнено; сгенерированные файлы обновлены |
| `dart run build_runner build` | не требовалось: аннотированные генерацией файлы не менялись |
| `dart format .` | 191 файл, 0 изменений |
| `flutter analyze` | `No issues found!` |
| `flutter test` | 158 тестов, все прошли |

## 5. Регрессия прошлых критериев

Для раунда 1 таблица содержит только критерии текущего раунда.

| Критерий | Раунд | Статус |
| --- | --- | --- |
| Публичный API совпадает с §1.2 (`ChartPoint`/`ChartSeries`/`ChartData`/`ChartState`/`AppChart`) | 1 | ✅ |
| `fl_chart` только в `lib/design_system/charts/internal/` | 1 | ✅ |
| Деньги только `BigInt`, `double` — только геометрия | 1 | ✅ |
| Шесть состояний, Disabled без жестов, Error с повтором | 1 | ✅ |
| Палитра `primary → orange → blue → primaryDeep`, `income`/`expense` по `tone` | 1 | ✅ |
| Сокращения оси: «1,0 тыс.», «1,0 млн», отрицательные, `10^18` | 1 | ✅ |
| Прореживание 31 подписи и отсутствие overflow на 320 dp | 1 | ✅ |
| Вертикальный drag прокручивает `ListView`, выделение не меняется | 1 | ✅ |
| Две валюты не суммируются, валюта видна в легенде и tooltip | 1 | ✅ |
| Reduced motion отключает анимацию | 1 | ✅ |
| Маршрут демонстрации не добавлен, `lib/app/` не импортирует `development/` | 1 | ✅ |
| Паритет `ru`/`en` ARB и сгенерированные l10n | 1 | ✅ |
| Существующие тесты приложения зелёные | 1 | ✅ |

## 6. Follow-up

- Подключить `AppChart` к блоку «Динамика» в Report — отдельная задача
  (`docs/design/screens/REPORT.md` §5).
- Ручная визуальная проверка Light/Dark и локалей `ru`/`en` на устройстве по
  `docs/TESTING.md` §4.
- Решить, нужен ли `chartTooltipSeries` в коде или ключ следует удалить из
  таблицы локализации на следующем раунде.

## 7. Предлагаемое сообщение коммита

```text
feat(design-system): добавить Chart UI Kit на fl_chart

- добавить fl_chart ^1.3.2 и набор графиков line/area/bar/donut;
- вынести деньги в BigInt, оставив double только для геометрии;
- добавить шесть состояний, легенду, tooltip и жесты без pan;
- добавить ключи chart* в ru/en и сгенерировать l10n;
- добавить демонстрацию без маршрута и тесты набора;
- синхронизировать документацию дизайн-системы.
```
