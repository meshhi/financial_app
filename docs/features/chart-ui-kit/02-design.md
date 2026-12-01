---
feature: chart-ui-kit
round: 1
stage: design
status: approved
updated: 2026-12-01
---

# Дизайн: Chart UI Kit

## 1. Затрагиваемые модули и слои

| Слой | Что меняется |
| --- | --- |
| domain | Не меняется. `Money`, `MoneyFormatter`, `AmountConverter`, `AnalyticsService`, `PlanSummaryService` и финансовая модель не затрагиваются. `ChartPoint`/`ChartSeries`/`ChartData` — UI-примитивы дизайн-системы, а не доменные сущности: `BigInt` в них только транспортирует уже подготовленные экраном суммы. |
| data | Не меняется. Новых таблиц, DAO, репозиториев и миграций нет. |
| application | Не меняется. Набор не читает Riverpod, не агрегирует операции и не конвертирует валюты. `lib/app/di.dart` не меняется. |
| presentation | В этом раунде Report/Plan/Home не подключаются. Появляются UI Kit в `lib/design_system/charts/` и демонстрация в `lib/development/charts/` без маршрута. |

### 1.1. Размещение и границы

Набор живёт внутри дизайн-системы, потому что это переиспользуемые
визуальные компоненты без знания о фичах (`COMPONENTS.md` §7, `DESIGN_SYSTEM.md`
§4). Структура:

```
lib/design_system/charts/
  chart_models.dart        ChartPoint, ChartSeries, ChartData, валидация входа
  chart_state.dart         sealed ChartState и шесть состояний
  chart_style.dart         палитра серий, motion, геометрия слотов и баров
  chart_axis.dart          проекция BigInt, nice-тики, сокращения, прореживание
  app_chart.dart           публичный фасад: тип + состояние + легенда + семантика
  chart_legend.dart        легенда серий и категорий
  internal/                единственное место импорта fl_chart
    chart_gesture_layer.dart
    chart_line_body.dart
    chart_bar_body.dart
    chart_donut_body.dart
```

Правила:

- `internal/` не экспортируется из `design_system.dart`; снаружи доступны только
  `chart_models.dart`, `chart_state.dart` и `app_chart.dart` (плюс
  `chart_legend.dart` как самостоятельный компонент).
- `fl_chart` импортируется **только** файлами `charts/internal/*.dart`.
  Исключение закреплено тестом `chart_library_isolation_test.dart`.
- Набор не читает провайдеры, не обращается к базе и не принимает решений о том,
  какие данные показать. Выбор состояния — всегда экран.
- Набор не задаёт глобальных настроек темы, не добавляет `ThemeExtension` и не
  меняет `AppTheme`.

### 1.2. Публичный API

```dart
enum ChartType { line, bar, donut, area }

enum ChartSeriesTone { brand, income, expense }

@immutable
class ChartPoint {
  const ChartPoint({
    required this.label,   // локализованная подпись экрана; может быть пустой
    required this.minor,   // минимальные денежные единицы
    this.semanticLabel,
  });
}

@immutable
class ChartSeries {
  const ChartSeries({
    required this.id,            // стабильный идентификатор серии
    required this.label,         // локализованное название от экрана
    required this.currencyCode,  // валюта всей серии
    required this.decimalDigits, // знаков после запятой в валюте
    required this.points,
    this.tone = ChartSeriesTone.brand,
  });
}

@immutable
class ChartData {
  ChartData({required this.series, this.periodLabel});
  final List<ChartSeries> series;
  final String? periodLabel; // охват для семантики: «Ноябрь 2026»
}

enum ChartDataIssue {
  empty,
  donutNegativeValue,
  donutMultipleSeries,
  barSeriesLengthMismatch,
}

sealed class ChartState {
  const ChartState();
  const factory ChartState.data(ChartData data, {String? warning}) = ChartDataState;
  const factory ChartState.loading() = ChartLoadingState;
  const factory ChartState.empty({String? title, String? message}) = ChartEmptyState;
  const factory ChartState.error({
    String? message,
    String? details,
    VoidCallback? onRetry,
  }) = ChartErrorState;
  const factory ChartState.disabled(ChartData data, {String? warning}) = ChartDisabledState;
  const factory ChartState.notApplicable({String? title, String? message}) = ChartNotApplicableState;
}

class AppChart extends StatefulWidget {
  const AppChart({
    super.key,
    required this.type,
    required this.state,
    required this.height,
    this.showLegend = true,
    this.showLegendValues = false,
    this.semanticsSummary,
  });
}
```

Контракт с потребителем:

- `ChartData.series` — минимум одна серия; каждая серия содержит одну валюту.
- Для Donut передаётся ровно одна серия; несколько серий или отрицательное
  значение — нарушение контракта, набор показывает Error с локализованным
  текстом (`chartDonutMultipleSeries`, `chartDonutNegativeValue`).
- Для Bar все серии содержат одинаковое число точек: категория определяется
  позицией. Расхождение длин — Error (`chartBarSeriesLengthMismatch`).
- Серия без точек или пустой `series` — Empty state.
- `height` обязателен: высоту задаёт экран, набор не задаёт соотношение сторон.
- Подписи, названия категорий и предупреждение о неполной конвертации приходят
  от экрана уже локализованными; набор не переводит пользовательские строки.
- `semanticsSummary` — необязательное уточнение для скринридера; по умолчанию
  набор собирает описание сам (см. §1.9).

`ChartData` реализует `==`/`hashCode` по содержимому (`Object.hashAll`,
`listEquals`), чтобы повторная передача тех же данных не перезапускала
анимацию и не сбрасывала выбранную точку.

### 1.3. Внутренняя архитектура поверх FL Chart

```
app_chart.dart
  ├─ ChartStateView: loading → AppSkeleton, empty/notApplicable → AppEmptyState,
  │                  error → AppInlineError
  ├─ ChartWarning (предупреждение экрана, не ошибка)
  ├─ ChartLegend
  └─ _ChartCanvas (StatefulWidget)
       ├─ ChartSelectionController (ValueNotifier<int?>)
       ├─ ChartGestureLayer (RawGestureDetector: tap + horizontal drag)
       ├─ internal/chart_line_body.dart  → LineChart (Line и Area)
       ├─ internal/chart_bar_body.dart   → BarChart (группированные столбцы)
       ├─ internal/chart_donut_body.dart → PieChart
       └─ ChartTooltipCard (позиционируется в Stack, без Overlay)
```

Решения:

- **Tooltip рисуется набором, а не библиотекой.** `lineTouchData`,
  `barTouchData`, `pieTouchData` отключены (`enabled: false`), поэтому текст,
  валюта и `BigInt` не проходят через API библиотеки. Один `ChartTooltipCard`
  обслуживает все четыре типа, использует `blackSurface` + `onPrimary` и
  позиционируется по `ChartGeometry` с ограничением внутри области графика.
- **Жесты тоже принадлежат набору.** fl_chart не получает pan-распознаватель,
  поэтому вертикальный жест не перехватывается (см. §1.7).
- **Подсветка выбора.** Line/Area: маркер-точка в `Stack` поверх графика.
  Bar: пересборка `BarChartRodData.borderSide` только у выбранного столбца.
  Donut: `radius` и `borderSide` выбранного сектора. Пересборка затрагивает
  только `ValueListenableBuilder` вокруг нужного тела, а не весь экран.
- **Геометрия.** `ChartGeometry` хранит `plotLeft/plotTop/plotRight/plotBottom`.
  Левое поле равно `reservedSize` оси значений, нижнее — `reservedSize` оси
  категорий; те же числа передаются в `titlesData`, поэтому отображение
  «индекс ↔ пиксель» детерминировано и не зависит от внутренних отступов
  библиотеки.
- Используемые API 1.3.2: `LineChart(data, duration:, curve:)`,
  `BarChart(data, duration:, curve:)`, `PieChart(data, duration:, curve:)`,
  `SideTitleWidget(meta: TitleMeta, child:)`, `BarChartData.groupsSpace`,
  `BarChartGroupData.barsSpace`, `PieChartSectionData.borderSide`.
- Собственные tooltip-колбэки `getTooltipItems`/`getTooltipColor` не
  используются: они вернули бы форматирование внутрь библиотеки и потребовали
  бы включить встроенную обработку касаний.

### 1.4. Деньги, проекция и точность

- Суммы в моделях — `BigInt` минимальных единиц. Суммирование, сравнение и
  поиск минимума/максимума выполняются в `BigInt`.
- В `double` переводится только **отношение**, а не сумма:

```dart
// ChartValueScale: 0..2^20 фиксированных шагов, без деления BigInt на double.
int stepsOf(BigInt value) =>
    ((value - min) * BigInt.from(1 << 20)) ~/ (max - min); // 0 .. 1048576
double ratioOf(BigInt value) => stepsOf(value) / (1 << 20);
```

  При `max == min` отношение вырождено: для Line это `0.5` (линия по центру),
  для Bar и Area — `0` (базовая линия внизу, столбцы нулевой высоты); нулевая
  линия при этом рисуется всегда.
- `ChartValueScale` строится по всем сериям графика. Для Bar и Area домен
  включает ноль (столбцы и заливка имеют базу), для Line — фактический диапазон;
  нулевая линия рисуется, если ноль попадает в домен.
- Гарантии видимости: область построения сжимается на `spotRadius + 2` dp, чтобы
  крайние точки не обрезались; столбец с ненулевым значением получает минимум
  2 dp высоты от базовой линии; ненулевая точка линии — минимум 2.5 dp радиуса.
- Donut: `PieChartSectionData.value` — геометрический вес (доли, умноженные на
  1000), а не деньги. Доли считаются как `value * 2^20 ~/ total` в `BigInt`.
- Точные суммы в tooltip, легенде и центре Donut формируются существующим
  `formatMinor` из `lib/shared/formatters/money_formatter.dart`. Форматтер и
  `Money` не меняются.

### 1.5. Палитра серий

`ChartPalette.resolve(context, {required int index, ChartSeriesTone tone})`:

| Порядок | Токен | Условие |
| --- | --- | --- |
| 0 | `context.appColors.primary` | серия или категория без семантики |
| 1 | `context.appColors.orange` | то же |
| 2 | `context.appColors.blue` | то же |
| 3 | `context.appColors.primaryDeep` | то же |
| — | `context.appColors.income` | `ChartSeriesTone.income` |
| — | `context.appColors.expense` | `ChartSeriesTone.expense` |

- Порядок фиксирован и не зависит от данных; при `index > 3` цвет берётся
  `index % 4`. Семантика `income`/`expense` не участвует в круговом порядке.
- Line/Area/Bar: цвет определяется индексом серии и её `tone`.
- Donut: цвет определяется индексом категории; `tone` серии на секторы не
  распространяется, иначе все доли стали бы одного цвета.
- Area: заливка — цвет серии с `withValues(alpha: 0.18)` в Light и `0.24` в
  Dark; сетка — `divider`, нулевая линия — `border`, подписи осей —
  `textSecondary`, подписи легенды — `textPrimary`.
- Disabled: приглушаются только цвета серий (`alpha: 0.45`); подписи остаются
  `textSecondary`, чтобы значения читались. Общий `Opacity` не применяется.
- Отступы компоновки — `AppSpacing` (`groupsSpace` = `sm`, `barsSpace` =
  `xxs`, минимальная высота столбца = `xxs`, порог касания = `xl`); радиус
  столбцов и tooltip — `AppRadii.small`, причём fl_chart ограничивает радиус
  столбца его шириной. Остальные числа (радиус точки, ширина линии, границы
  ширины оси) — внутренняя геометрия графика, а не отступы экрана.
- Новые цветовые токены не вводятся, литералы `Color(0x...)` в наборе
  отсутствуют, кроме прозрачности.

### 1.6. Ось значений, сокращения и прореживание

**Проекция и тики.** `ChartAxisTicks.compute(min, max, maxTicks)` работает в
`BigInt`: шаг выбирается из ряда `1, 2, 5 × 10^k` минимальным, который не меньше
`ceil(span / (maxTicks - 1))`; тики идут от `floor(min / step) * step` до `max`.
Для валют с дробной частью шаг по возможности кратен `10^decimalDigits`, поэтому
подписи остаются целыми единицами; мелкие диапазоны допускают шаг в минимальных
единицах. `maxTicks` вычисляется из высоты области: `(plotHeight / (AppSpacing.lg * scale)).floor().clamp(2, 5)`.

**Сокращение.** `ChartAxisLabelFormatter.format(minor, decimalDigits, l10n)`
считает в десятых долях денежной единицы (`tenths = round(|minor| * 10 / 10^d)`,
целочисленно, без `double`):

1. `tenths < 10 000` (меньше 1 000 единиц) — число без суффикса: целая часть с
   разделителями локали, дробная — только если она ненулевая.
2. Иначе выбирается уровень `тыс.` → `млн` → `млрд` и значение округляется до
   одного знака: `scaledTenths = (tenths + divisor ~/ 2) ~/ divisor`.
3. Если `scaledTenths >= 10 000`, уровень повышается и пересчёт повторяется:
   `999 999` → «1,0 млн», а не «1000,0 тыс.».
4. Подпись собирается ключом `chartAxisAbbreviated(value, suffix)`, поэтому
   пробел между числом и суффиксом задаётся локалью, а не кодом.
5. Отрицательные значения получают префикс `-`; код валюты на ось не выводится.

**Прореживание подписей категорий.** `ChartAxisLabels.selectIndices(points, maxLabels)`
возвращает индексы для вывода: `step = ceil((count - 1) / (maxLabels - 1))`,
первый и последний индекс включаются всегда, промежуточные — по шагу; если
последняя пара ближе `minGap`, промежуточная подпись отбрасывается.
`maxLabels` считается по реальной ширине подписей через `TextPainter` с
`AppTypography.caption` и текущим `TextScaler`:

```
maxLabels = (plotWidth / (maxLabelWidth + AppSpacing.sm)).floor().clamp(2, count)
```

Подписи не наезжают друг на друга при 31 точке и на 320 dp; каждое значение
остаётся доступным через нажатие и перетаскивание. Слишком широкая подпись оси
значений не обрезается ellipsis: она либо влезает, либо не выводится, а точное
значение остаётся в tooltip.

**Ширина оси.** `reservedSize` левой оси — измеренная ширина самой широкой
подписи, ограниченная `[32, 72] dp` и умноженная на `TextScaler`; нижней —
`[18, 32] dp`. Эти же значения использует `ChartGeometry`, поэтому попадание
пальцем совпадает с нарисованными точками.

### 1.7. Жесты и прокрутка

- `ChartGestureLayer` регистрирует только `TapGestureRecognizer` и
  `HorizontalDragGestureRecognizer` через `RawGestureDetector`
  (`behavior: HitTestBehavior.opaque`). Pan-распознавателя нет, поэтому
  вертикальное движение выигрывает арена у родительского `Scrollable`, и экран
  прокручивается.
- Горизонтальное перетаскивание: на каждом `update` вычисляется ближайший индекс
  (`ChartGeometry.indexAt(dx)`), выделение и tooltip следуют за пальцем без
  отпускания. На `end`/`cancel` выделение и tooltip скрываются.
- Нажатие: если расстояние до центра ближайшей точки/столбца больше
  `ChartStyle.touchSlop = 20 dp` (зона 40 dp), выделение снимается; иначе
  выбирается точка и tooltip остаётся до нажатия вне или смены состояния.
- Donut: только нажатие. `ChartDonutGeometry.hitTest` проверяет радиус
  (`centerSpaceRadius .. внешний радиус`) и угол, накопленный из долей `BigInt`.
  Нажатие вне кольца снимает выделение.
- Disabled: слой жестов не монтируется, распознаватели не регистрируются.
- Выделение сбрасывается при смене состояния, смене типа, изменении данных,
  уходе с экрана (`dispose`) и при смене локали/темы, если индекс вышел за
  границы. Tooltip живёт внутри `Stack` графика, а не в `Overlay`, поэтому не
  может остаться поверх другого экрана.

### 1.8. Анимация и reduced motion

- `ChartMotion.durationOf(context)` возвращает `200 ms` (в диапазоне 180–240 мс)
  или `Duration.zero` при `MediaQuery.disableAnimationsOf(context) == true`.
  Чистая функция `ChartMotion.durationFor({required bool disableAnimations})`
  используется в unit-тестах, `durationOf` — только обёртка над `MediaQuery`.
- Кривая — `Curves.easeOut`, передаётся в `duration`/`curve` всех трёх тел.
- Анимируется только появление и смена данных; выделение и tooltip не
  анимируются, бесконечных анимаций и мерцаний нет.
- При повторной передаче равных данных (`ChartData == ChartData`) цель анимации
  не меняется, поэтому видимого мигания и сброса tooltip нет.

### 1.9. Доступность и семантика

- Корневой `Semantics(container: true, enabled: state is! ChartDisabledState)`
  с описанием: тип графика, охват и ключевые значения.
- Охват: `chartSemanticsCoverage(first, last)` по первой и последней непустым
  подписям; если подписей нет — `chartSemanticsPointCount(count)` с plural.
- Значения: для каждой серии (до четырёх) последняя точка в виде
  `chartSemanticsValue(series, point, amount)`; суммы — точные, из `BigInt`.
- `semanticsSummary` экрана, если передан, заменяет автоматические значения.
- Внутреннее содержимое графика обёрнуто в `ExcludeSemantics`: библиотека не
  добавляет собственных узлов.
- Легенда: каждая строка — `Semantics(label: chartLegendLabel(label, currency))`,
  цвет не является единственным носителем смысла.
- Tooltip и подписи не мельче `AppTypography.caption` (12 sp), ниже 11 sp шрифт
  не опускается; при системном масштабе текста подписи пересчитываются.

## 2. Модель данных

- Таблицы и поля: новых таблиц и полей нет. `ChartData` существует только в
  памяти и не сохраняется.
- Версия схемы Drift: без изменений, миграция не создаётся.
- Миграция: отсутствует. `lib/core/database/` не затрагивается.

## 3. Репозитории, сервисы, провайдеры

- Новых репозиториев, сервисов и провайдеров нет: набор не знает о данных.
- `lib/app/di.dart` не меняется, регистрация зависимостей не требуется.
- Компоненты не читают Riverpod (`DESIGN_SYSTEM.md` §7). Локальное состояние —
  `ChartSelectionController` внутри `AppChart`.
- Новых доменных сервисов нет: агрегация, конвертация и выбор периода остаются
  ответственностью экранов.

### 3.1. Новая зависимость `fl_chart`

- **Задача:** четыре типа графиков с осями, интерактивом и группированными
  столбцами. Собственная отрисовка потребовала бы реализовать оси, тики,
  раскладку подписей, hit-testing и анимацию — то есть дублировать библиотеку
  внутри приложения (`AGENTS.md` §3.3).
- **Версия:** `fl_chart: ^1.3.2` в `dependencies`. Требования пакета: Dart
  `>=3.6.2 <4.0.0`, Flutter `>=3.27.4`; проект использует Dart 3.14.0 и
  Flutter 3.50.1, версия содержит исправления совместимости с Flutter 3.50.
- **Почему не альтернативы:** `syncfusion_flutter_charts` — отдельная лицензия и
  большой объём; `graphic` — собственная грамматика графиков, избыточна для
  четырёх типов; `charts_flutter` — архивный пакет; WebView/JS — нарушает
  offline-first, доступность и размер сборки.
- **Ограничение использования:** импорт разрешён только в
  `lib/design_system/charts/internal/`; это проверяется тестом, а не соглашением.
- **Побочные эффекты:** меняются `pubspec.yaml` и `pubspec.lock`, растёт размер
  APK; CI `verify` пересобирает зависимости и должен остаться зелёным.

## 4. Список файлов

Создать — дизайн-система:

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

Создать — демонстрация без маршрута:

- `lib/development/charts/chart_gallery.dart`
- `lib/development/charts/chart_gallery_samples.dart`

Создать — тесты:

- `test/design_system/charts/chart_axis_test.dart`
- `test/design_system/charts/chart_scale_test.dart`
- `test/design_system/charts/chart_models_test.dart`
- `test/design_system/charts/chart_style_test.dart`
- `test/design_system/charts/app_chart_states_test.dart`
- `test/design_system/charts/app_chart_interaction_test.dart`
- `test/design_system/charts/app_chart_layout_test.dart`
- `test/design_system/charts/app_chart_motion_test.dart`
- `test/design_system/charts/chart_library_isolation_test.dart`

Изменить — общие слои (без этих пунктов разработчик не имеет права их трогать):

- `pubspec.yaml` — добавить `fl_chart: ^1.3.2`.
- `pubspec.lock` — результат `flutter pub get`, не редактируется вручную.
- `lib/design_system/design_system.dart` — экспорт `charts/app_chart.dart`,
  `charts/chart_models.dart`, `charts/chart_state.dart`, `charts/chart_legend.dart`.
- `lib/l10n/app_en.arb` — новые ключи и `@`-метаданные плейсхолдеров.
- `lib/l10n/app_ru.arb` — те же ключи.

Изменить — генерируемые файлы (только через `flutter gen-l10n`):

- `lib/l10n/app_localizations.dart`
- `lib/l10n/app_localizations_en.dart`
- `lib/l10n/app_localizations_ru.dart`

Не изменяются: `lib/app/router.dart`, `lib/app/di.dart`, `lib/app/shell.dart`,
`lib/core/database/`, `lib/core/domain/`, `lib/shared/formatters/`,
`lib/features/**`, `lib/design_system/tokens/**`, `lib/design_system/theme/**`,
`analysis_options.yaml`, `AGENTS.md`.

## 5. Навигация и DI

- Маршруты не добавляются. `lib/app/router.dart` и тесты навигации не меняются.
- Демонстрация — обычный `StatelessWidget` в `lib/development/charts/`, ни к
  одному маршруту не подключён и из `lib/app/` не импортируется. Проверяется
  тестом: в таблице маршрутов нет пути, содержащего `development`, а в
  `lib/app/` нет импорта `development/`.
- Регистрация зависимостей не требуется: `AppChart` не получает провайдеров.
- Локализация и тема приходят из `BuildContext` (`AppLocalizations.of`,
  `context.appColors`, `MediaQuery`), поэтому смена языка и темы применяется без
  перезапуска.

## 6. Локализация

Все ключи добавляются одновременно в `app_en.arb` (шаблон) и `app_ru.arb`;
для параметрических строк добавляются `@`-метаданные с `placeholders`.

| Ключ | ru | en |
| --- | --- | --- |
| `chartEmptyTitle` | Нет данных для графика | No data for the chart |
| `chartEmptyMessage` | За выбранный период нечего показать. | There is nothing to show for the selected period. |
| `chartNotApplicableTitle` | График недоступен | Chart unavailable |
| `chartNotApplicableMessage` | Для этого периода график не применяется. | This chart does not apply to the selected period. |
| `chartErrorTitle` | Не удалось построить график | Could not build the chart |
| `chartInvalidData` | Данные графика некорректны | Chart data is invalid |
| `chartDonutNegativeValue` | Donut не поддерживает отрицательные значения | The donut chart does not support negative values |
| `chartDonutMultipleSeries` | Donut показывает одну серию | The donut chart shows a single series |
| `chartBarSeriesLengthMismatch` | Серии Bar должны содержать одинаковое число категорий | Bar series must have the same number of categories |
| `chartLoadingSemantics` | Загрузка графика | Loading the chart |
| `chartAxisAbbreviated` | {value} {suffix} | {value}{suffix} |
| `chartAxisSuffixThousand` | тыс. | K |
| `chartAxisSuffixMillion` | млн | M |
| `chartAxisSuffixBillion` | млрд | B |
| `chartLegendLabel` | {label} · {currency} | {label} · {currency} |
| `chartTooltipPoint` | {point}: {amount} | {point}: {amount} |
| `chartTooltipSeries` | {series}: {amount} | {series}: {amount} |
| `chartTooltipSeriesPoint` | {series} · {point}: {amount} | {series} · {point}: {amount} |
| `chartDonutTotal` | Всего: {amount} | Total: {amount} |
| `chartSemanticsLabel` | График: {type}. {coverage}. {values} | Chart: {type}. {coverage}. {values} |
| `chartSemanticsCoverage` | с {first} по {last} | from {first} to {last} |
| `chartSemanticsValue` | {series}, {point}: {amount} | {series}, {point}: {amount} |
| `chartSemanticsPoint` | Точка {index} | Point {index} |
| `chartSemanticsPointCount` | {count, plural, =1{1 точка} few{{count} точки} many{{count} точек} other{{count} точки}} | {count, plural, =1{1 point} other{{count} points}} |
| `chartTypeLine` | линейный | line |
| `chartTypeBar` | столбчатый | bar |
| `chartTypeDonut` | кольцевой | donut |
| `chartTypeArea` | площадной | area |

Правила:

- Точные суммы собираются `formatMinor`/`formatMoney` с `l10n.localeName` и
  подставляются в `{amount}`; сокращённые подписи оси — только через
  `chartAxisAbbreviated`.
- Пользовательские подписи (`ChartPoint.label`, `ChartSeries.label`) и текст
  предупреждения о конвертации не переводятся набором.
- Плюрализация `chartSemanticsPointCount` обязательна для `ru` (one/few/many).
- После добавления ключей выполняется `flutter gen-l10n`; сгенерированные файлы
  не редактируются. Существующий тест паритета `ru`/`en` покрывает новые ключи.

## 7. План тестов

| Уровень | Файл | Что проверяется |
| --- | --- | --- |
| unit | `chart_axis_test.dart` | `104 900` → «1,0 тыс.»; `999 999` → «1,0 млн» без «1000 тыс.»; `< 1 000` без суффикса; JPY (`decimalDigits: 0`) без дробной части; 3 знака не обрезаются; `10^18` не бросает и не даёт бесконечную строку; отрицательные; nice-тики в `BigInt`; прореживание 31 подписи до ≤ 4 с сохранением первой и последней |
| unit | `chart_scale_test.dart` | отношение монотонно, ненулевое значение даёт `ratio > 0`, `max == min` даёт `0.5`, отрицательный домен, точное отображение `9007199254740993` через `formatMinor` |
| unit | `chart_models_test.dart` | пустые серии → `empty`; отрицательный Donut → `donutNegativeValue`; две серии в Donut → `donutMultipleSeries`; разная длина серий Bar → `barSeriesLengthMismatch`; `==` по содержимому |
| unit | `chart_style_test.dart` | порядок палитры `primary → orange → blue → primaryDeep` и повтор по кругу; `income`/`expense` только по `tone`; геометрия группированных столбцов: столбцы одной категории не пересекаются при 320 dp, 31 категории и 3 сериях; `durationOf` = 200 мс и `Duration.zero` при `disableAnimations` |
| widget | `app_chart_states_test.dart` | все шесть состояний; Disabled показывает данные без жестов и без tooltip; NotApplicable не рисует осей; Empty без исключений; Error с повтором; локализация `ru`/`en` текстов состояний |
| widget | `app_chart_interaction_test.dart` | нажатие даёт точную сумму с кодом валюты; горизонтальный drag меняет индекс; отпускание скрывает tooltip; вертикальный drag внутри `ListView` прокручивает список и не меняет выделение; нажатие вне порога скрывает tooltip; две серии в разных валютах не суммируются, валюта каждой видна в легенде и tooltip; ось без кода валюты |
| widget | `app_chart_layout_test.dart` | 320 dp × 31 точка: нет overflow, подписи прорежены; `textScaler: 2.0` без overflow; высота из параметра; длинные названия категорий с ellipsis; смена темы и языка на открытом графике не бросает и обновляет подписи |
| widget | `app_chart_motion_test.dart` | `ChartMotion.durationOf` из контекста графика = 200 мс; при `MediaQuery(disableAnimations: true)` = `Duration.zero`; первый кадр без анимации не бросает |
| test (dart:io) | `chart_library_isolation_test.dart` | `package:fl_chart` встречается в `lib/` только под `lib/design_system/charts/internal/`; в `lib/app/` нет импорта `development/`; в `router.dart` нет маршрута демонстрации |

Integration-сценарии не добавляются: набор не работает с БД и провайдерами
(`docs/TESTING.md` §1). Существующий тест паритета ARB и тесты навигации должны
остаться зелёными.

Команды после реализации: `flutter pub get`, `flutter gen-l10n`,
`dart format .`, `flutter analyze`, `flutter test`.

## 8. Риски и откат

| Риск | Вероятность | Откат |
| --- | --- | --- |
| API `fl_chart 1.3.2` отличается от ожидаемого (`SideTitleWidget`, `groupsSpace`, `duration`) и правки выходят за дизайн | средняя | Изменения ограничены `charts/internal/`; при несовместимости обновить только внутренние адаптеры, публичный API не меняется. Принципиальная несовместимость — вернуться к ADR-011 и обсудить версию |
| Жест перетаскивания конфликтует с прокруткой экрана | средняя | Вертикальный жест не регистрируется набором; при регрессе — отключить горизонтальный drag флагом внутри набора, оставив только нажатие, и зафиксировать тестом |
| Проекция `BigInt → double` даёт невидимые точки или нулевые столбцы | низкая | Фиксированные шаги `2^20`, минимальная высота столбца и радиус точки; покрыто `chart_scale_test.dart` и `app_chart_layout_test.dart` |
| Подписи оси ломают layout на 320 dp или при `textScaler 2.0` | средняя | Ширина оси измеряется `TextPainter` и ограничивается; лишние подписи не выводятся; тест на 320 dp × 31 точка × 2.0 |
| Огромные суммы (`10^18` минимальных единиц) дают слишком длинную подпись | низкая | Принятое ограничение: три уровня суффиксов, подпись, не влезающая в ширину оси, не выводится; tooltip остаётся точным |
| Смена темы/языка оставляет устаревший tooltip | низкая | Tooltip строится в `build` из текущего `context` и сбрасывается при смене состояния/данных; тест в `app_chart_layout_test.dart` |
| Демонстрация попадает в релизный интерфейс | низкая | Маршрута нет, `lib/app/` не импортирует `development/`; проверяется `chart_library_isolation_test.dart` |
| `pubspec.lock` и сгенерированные l10n дают diff в CI | средняя | Выполнить `flutter pub get` и `flutter gen-l10n` перед коммитом; CI пересобирает файлы и сравнивает |
| Тёмная тема: заливка Area сливается с поверхностью | низкая | Alpha 0.18/0.24 и линии 2 dp; проверка вручную Light/Dark по `TESTING.md` §4 |

Откат целиком: удалить `lib/design_system/charts/`, `lib/development/charts/`,
`test/design_system/charts/`, убрать экспорт из `design_system.dart`, удалить
`fl_chart` из `pubspec.yaml` и выполнить `flutter pub get`. Ключи ARB можно
оставить (они не ломают сборку) или удалить вместе с `flutter gen-l10n`. ADR-011
помечается как отменённый, ADR-007 в части «fl_chart отложен» снова становится
актуальным. Схема БД и данные пользователя не затрагиваются, поэтому откат
безопасен.

## 9. Открытые вопросы

Открытых вопросов нет. Три спорных места закрыты решениями пользователя и
совпадают с проектными решениями §1:

1. **Суффиксы сумм.** Набор остаётся на трёх уровнях («тыс./млн/млрд»,
   «K/M/B»), четвёртый уровень не добавляется. Подпись оси, которая не влезает
   в допустимую ширину, не выводится; точное значение всегда доступно в tooltip.
2. **Категории Bar.** Все серии Bar содержат одинаковое число точек, категория
   определяется позицией; расхождение длин — нарушение контракта и состояние
   Error (`chartBarSeriesLengthMismatch`).
3. **Цвета Donut.** Секторы красятся по палитре категорий; `tone` серии на
   секторы не распространяется, семантика дохода или расхода видна в легенде и
   tooltip.

## 10. Порядок реализации

1. `pubspec.yaml` + `flutter pub get`; убедиться, что проект собирается без
   изменений кода.
2. `chart_models.dart`, `chart_state.dart` и валидация; unit-тесты моделей.
3. `chart_axis.dart` (проекция, тики, сокращения, прореживание) и
   `chart_style.dart` (палитра, motion, геометрия); unit-тесты.
4. `internal/chart_line_body.dart` + `chart_gesture_layer.dart` + tooltip:
   рабочий Line, затем Area поверх того же тела.
5. `internal/chart_bar_body.dart`: группированные столбцы и подсветка.
6. `internal/chart_donut_body.dart`: доли, центр, hit-test.
7. `app_chart.dart`: состояния, легенда, предупреждение, семантика.
8. Ключи ARB, `flutter gen-l10n`, экспорт в `design_system.dart`.
9. Демонстрация в `lib/development/charts/` на статических данных.
10. Полный прогон тестов, затем синхронизация документации (§11).

## 11. Документация: что синхронизировать после реализации

| Документ | Раздел | Что изменить |
| --- | --- | --- |
| `docs/design/CHARTS.md` | новый файл | Типы графиков, контракты `ChartPoint`/`ChartSeries`/`ChartData`/`ChartState`, шесть состояний, порядок палитры, формат оси и суффиксы, правила жестов и reduced motion, семантика, лимит 31 точки, правило «fl_chart только в `charts/internal/`» |
| `docs/design/COMPONENTS.md` | §6 | Добавить `AppChart` и `ChartLegend` с параметрами и ссылкой на `CHARTS.md`; новые цветовые токены не появляются |
| `docs/design/DESIGN_SYSTEM.md` | §3, §6, §7 | В структуру добавить `charts/`; в «Что уже покрыто» — «Графики: `AppChart`, `ChartLegend`»; в ограничения — импорт `fl_chart` только внутри набора |
| `docs/design/screens/REPORT.md` | §5 «Отложено» | Убрать утверждение, что `fl_chart` не подключён; зафиксировать, что набор доступен, а блок «Динамика» остаётся отдельной задачей |
| `docs/TESTING.md` | §2, §5 | В матрицу добавить строку «Графики» (состояния, сокращённые подписи, валюты, группированные столбцы, жесты, 320 dp, тема/язык); из §5 убрать пункт про `fl_chart`, оставив «блок Динамика в Report» |
| `docs/design/ANIMATIONS.md` | §2, §7 | Добавить строку «Появление данных графика — 200 мс, `easeOut`, `design_system/charts/chart_style.dart`»; отметить отключение при reduced motion |
| `docs/design/COLOR_SYSTEM.md` | §7 | Добавить пункт о прозрачности заливки Area и приглушении серий в Disabled (alpha 0.18/0.24 и 0.45); значения палитры не меняются |
| `docs/DECISIONS.md` | ADR-007, ADR-011 | В ADR-011 зафиксировано новое решение; ADR-007 не переписывается, но его пункт «`fl_chart` отложен» считается устаревшим и на ADR-011 ссылается новый текст |

`AGENTS.md`, `docs/design/THEMES.md` и `docs/architecture/LOCALIZATION.md` не
меняются: новых тем, токенов и механизмов локализации нет.
