# Компоненты

Публичный API: `lib/design_system/design_system.dart`.
Каждый компонент работает в Light и Dark Theme и не читает провайдеры.

## 1. Поверхности и каркас

### `AppCard`

Базовая карточка: цвет `surface`, радиус по умолчанию 20, мягкая тень, тонкая
граница в Light Theme.

```dart
AppCard(
  onTap: openAccount,
  child: Row(children: [...]),
)
```

Параметры: `padding`, `radius`, `color`, `border`, `shadows`, `onTap`,
`clipBehavior`. Для строк списка используются `radius: AppRadii.medium` (16 dp),
padding 14 dp и `shadows: []`, чтобы не создавать «лестницу» из теней.

### `AppScaffold`

Обертка над `Scaffold` с фоном темы. Поддерживает `appBar`,
`bottomNavigationBar`, `floatingActionButton`, `safeArea`,
`extendBodyBehindAppBar`.

### `AppConstrainedListView`

Ограничивает контент 760 dp и центрирует его на широких экранах. Отступы
зависят от ширины: 16 dp на телефоне, 24 dp Starting с 600 dp. Нижний отступ
112 dp оставляет место для нижней навигации. Используется на всех экранах
со списками, кроме Home с его собственным Hero-макетом.

### `AppDivider`

Разделитель цвета `divider` с настраиваемыми отступами.

### `AppBottomSheet`

Контент модального шита с верхними радиусами 30 dp, «ручкой» и заголовком.
Показ — через `showAppBottomSheet<T>(context, builder: ...)`.

### `AppSearchablePicker<T>`

Показ — через `showAppSearchablePicker<T>(context, title:, options:, label:)`.
Строка поиска, отфильтрованный список, галочка у выбранного значения и
состояние «Ничего не найдено». Возвращает `null` при закрытии без выбора.

## 2. Навигация

### `AppBottomNavigation`

Четыре раздела (`Home`, `Report`, `Plan`, `Settings`) и отдельная центральная
кнопка `+`. `selectedIndex == -1` означает подэкран без активного раздела.

```dart
AppBottomNavigation(
  selectedIndex: index,
  onDestinationSelected: onSelect,
  onAddPressed: openSheet,
)
```

Высота 96 dp, панель 76 dp с радиусом 20 (`AppRadii.large`), кнопка `+`
выступает над панелью.
Кнопка имеет ключ `add-transaction-button`.

### `FloatingAddButton`

Градиентная круглая кнопка 52 dp с фиолетовым свечением и семантикой
«Добавить операцию».

### `AppBackButton`

Круглая кнопка назад на поверхности `surface`.

## 3. Заголовки и действия

### `AppSectionHeader`

Заголовок секции с необязательным действием справа (`actionLabel` + `onAction`),
иконкой информации (`showInfo`, `infoText`) и произвольным `trailing`.
При `onTap` вся строка становится интерактивной.

### Кнопки

| Компонент | Назначение |
| --- | --- |
| `AppPrimaryButton` | Основное действие, `expanded`, `isLoading` |
| `AppSecondaryButton` | Второстепенное действие с границей |
| `AppTextButton` | Текстовое действие |
| `AppIconButton` | Круглая иконка с tooltip |
| `AppGradientCircleButton` | Брендовая круглая кнопка |

Минимальная высота основных кнопок — 48 dp, текстовых — 44 dp.

## 4. Выбор

- `AppChip` — pill-чип, выбранное состояние `primarySoft` / `primaryDeep`.
- `AppSegmentedControl<T>` — сегменты в общем треке, анимированная «таблетка».
- `AppPeriodSelector<T>` — pill-селектор периода с `PopupMenuButton`.
  `onHero: true` включает светлый вариант для цветного фона.

## 5. Состояния

### `AppEmptyState`

Icon-based Illustrated: иконка в мягком круге, заголовок, описание и
необязательное действие. Этот вариант принят как стандарт MVP, отдельные
иллюстрации не требуются. `compact` уменьшает вертикальные отступы для секций
Home.

### `AppSkeleton` / `AppSkeletonLine`

Статичные блоки загрузки. Мерцание намеренно не используется: оно отвлекает и
расходует батарею. Геометрия повторяет реальный контент.

### `AppInlineError`

Ошибка внутри секции: мягкий `expenseSoft` фон, сообщение, детали и
необязательная кнопка «Повторить». Не заменяет экран целиком.

### `AppOfflineIndicator`

Компактная капсула «Нет подключения». Компонент не определяет сеть сам.
На Home пока не подключен: источника состояния сети в MVP нет.

## 6. Финансовые компоненты

### `MoneyAmount`

Точный вывод `BigInt` через `formatMinor` с разделителями текущей локали,
tabular figures, опциональные `prefix` и `showCurrency`. Форматирование описано
в `docs/architecture/LOCALIZATION.md`.

```dart
MoneyAmount(
  minor: balance,
  currencyCode: 'RUB',
  decimalDigits: 2,
  locale: l10n.localeName,
)
```

### `BalanceHeader`

Заголовок баланса для Hero: подпись, крупная сумма, дельта, предупреждение,
skeleton при загрузке и inline-ошибка с повтором. `onDark` переключает
цветовую схему для цветного фона.

### `IncomeExpenseSummaryCard`

Карточка показателя: иконка, подпись, крупная сумма или skeleton.

### `AccountCard`

Строка счета: иконка типа, название, подпись «тип · валюта», сумма.

### `ExpandableAccountSection`

Раскрывающаяся секция: заголовок с вращающейся стрелкой и `AnimatedSize`.
Состояние раскрытия передается снаружи, компонент его не хранит.

### `TransactionListItem`

Строка операции: иконка категории, заголовок, подпись, сумма с цветом по типу.

### `AppListRow`

Строка справочника: иконка, заголовок, подпись, произвольный `trailing` и
`chevron_right` для перехода. Использует `AppCard` с `shadows: []`, чтобы строки
не создавали «лестницу» теней.

### `CategoryIcon`

Иконка и цвет по названию категории и типу операции. Выбор цвета стабилен для
одного названия.

### `AppProgressBar` / `AppCircularProgress`

Линейный и кольцевой прогресс с закругленными концами. Используются в Report
и Plan; на Home не показываются.

### `AppInsightBanner`

Черная капсула с фиолетовым акцентом. Показывать только при наличии реального
источника инсайта; на Home скрыта.

### `AppChart`

Фасад набора графиков: `line`, `area`, `bar`, `donut`. Принимает `type`,
`state` (шесть состояний: `data`, `loading`, `empty`, `error`, `disabled`,
`notApplicable`), обязательную `height` и опциональные `showLegend`,
`showLegendValues`, `semanticsSummary`. Суммы — `BigInt` минимальных единиц;
набор не агрегирует данные и не конвертирует валюты.

```dart
AppChart(
  type: ChartType.bar,
  state: ChartState.data(data, warning: conversionWarning),
  height: 240,
  showLegendValues: true,
)
```

Контракты моделей, палитра, ось, жесты и ограничения — в `CHARTS.md`.
`package:fl_chart` импортируется только внутри набора, новые цветовые токены не
появляются.

### `ChartLegend`

Легенда серий (Line/Area/Bar) или категорий (Donut): цветной маркер, название и
код валюты; опционально — значение последней точки. Цвет не является
единственным носителем смысла, каждая строка подписана для скринридера.

## 7. Правила добавления компонента

1. Компонент решает повторяющуюся задачу минимум на двух экранах.
2. Он не импортирует фичи и не знает о доменных моделях, кроме допустимых
   примитивов (`BigInt`, `TransactionKind` для иконки).
3. Все цвета и размеры — из токенов.
4. Есть состояние загрузки или пустоты, если оно нужно потребителю.
5. Компонент добавляется в `design_system.dart` и в этот документ.
