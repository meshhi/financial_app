# Дизайн-система

## 1. Назначение

`lib/design_system/` — единый слой визуальных решений приложения. Он задает
цвета, типографику, отступы, радиусы, тени, темы и переиспользуемые компоненты,
чтобы экраны не собирались из разрозненных `Container` и случайных значений.

Дизайн-система не содержит бизнес-логики и не обращается к базе данных. Она
принимает готовые значения и отображает их. Финансовые расчеты остаются в
`domain`/`application` слоях соответствующих фич.

## 2. Визуальное направление

- Modern Fintech: спокойные поверхности, крупные скругления, мягкие тени.
- Брендовый фиолетовый как акцент, оранжевый и синий как вспомогательные.
- Белая (в Dark Theme — темная) панель контента поверх цветного Hero.
- Плотная, но воздушная компоновка: 4 dp сетка, секции по 24 dp.
- Inter во всех текстах, табличные цифры во всех денежных суммах.
- Светлая и темная темы проектируются независимо, а не инверсией.

Утвержденный референс: `docs/design/references/finance-ui-reference.png`.

## 3. Структура

```
lib/design_system/
  design_system.dart          публичный barrel-файл
  tokens/
    app_colors.dart           палитра, AppThemeColors, context.appColors
    app_spacing.dart          отступы
    app_radii.dart            радиусы
    app_shadows.dart          тени
    app_typography.dart       типографическая шкала
  theme/
    app_theme.dart            AppTheme.light / AppTheme.dark
  components/
    ...                       общие и финансовые компоненты
  charts/
    ...                       AppChart, ChartLegend и внутренние адаптеры
```

Правило импорта: экран подключает один файл.

```dart
import '../../design_system/design_system.dart';
```

Прямой импорт внутренних файлов (`tokens/...`, `components/...`) допустим
только внутри самой дизайн-системы.

## 4. Слои

| Слой | Ответственность |
| --- | --- |
| Tokens | Числовые и цветовые константы, не зависящие от виджетов |
| Theme | Сборка `ThemeData` из токенов для Light и Dark |
| Components | Виджеты без знания о фичах и репозиториях |
| Feature UI | Композиция компонентов и реальные данные |

Компонент не должен знать, откуда пришли данные, и не должен сам решать,
показывать ли ему пустое состояние вместо списка. Это решение экрана.

## 5. Базовые правила

1. Цвет берется только из `context.appColors` или `Theme.of(context).colorScheme`.
   Литералы `Color(0x...)` в экранах запрещены, кроме прозрачности.
2. Отступы — из `AppSpacing`, радиусы — из `AppRadii`.
3. Денежные суммы выводятся через `formatMinor`/`formatMoney` и стили
   `AppTypography.balance` / `amount` / `amountLarge` с tabular figures.
4. `double` не используется для денег. Компоненты принимают `BigInt minor`.
5. Новый визуальный паттерн сначала добавляется в дизайн-систему, затем
   используется на экране.
6. Компонент обязан корректно выглядеть в обеих темах и при крупном шрифте.
7. Интерактивные элементы имеют семантику (`Semantics`, `tooltip`) и зону
   нажатия не меньше 40–48 dp.

## 6. Что уже покрыто

- Поверхности: `AppCard`, `AppScaffold`, `AppDivider`, `AppBottomSheet`.
- Навигация: `AppBottomNavigation`, `FloatingAddButton`, `AppBackButton`.
- Заголовки: `AppSectionHeader`.
- Действия: `AppPrimaryButton`, `AppSecondaryButton`, `AppTextButton`,
  `AppIconButton`, `AppGradientCircleButton`.
- Выбор: `AppChip`, `AppSegmentedControl`, `AppPeriodSelector`.
- Состояния: `AppEmptyState`, `AppSkeleton`, `AppInlineError`,
  `AppOfflineIndicator`.
- Финансы: `MoneyAmount`, `BalanceHeader`, `IncomeExpenseSummaryCard`,
  `AccountCard`, `ExpandableAccountSection`, `TransactionListItem`,
  `CategoryIcon`, `AppProgressBar`, `AppCircularProgress`, `AppInsightBanner`.
- Графики: `AppChart`, `ChartLegend` (`CHARTS.md`).

Подробные контракты — в `COMPONENTS.md`.

## 7. Ограничения

- Дизайн-система не заменяет локализацию: подписи приходят из `AppLocalizations`,
  правила описаны в `docs/architecture/LOCALIZATION.md`.
- Компоненты не читают Riverpod-провайдеры.
- Компоненты не форматируют даты и не группируют операции: это работа экрана.
- `AppInsightBanner` и `AppOfflineIndicator` реализованы, но не подключены к
  Home, пока нет реального источника данных.
- `package:fl_chart` импортируется только внутри набора графиков
  (`lib/design_system/charts/internal/`); снаружи доступны `AppChart`,
  `ChartLegend`, модели и состояния. Ограничение закреплено тестом.
