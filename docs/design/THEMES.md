# Темы

## 1. Где собираются темы

`lib/design_system/theme/app_theme.dart`:

```dart
static final ThemeData light = _build(AppThemeColors.light);
static final ThemeData dark = _build(AppThemeColors.dark);
```

Обе темы собираются одной функцией `_build(AppThemeColors)`. Отличаются только
значения токенов, поэтому структура, радиусы и типографика совпадают.

## 2. Что задает тема

| Область | Значение |
| --- | --- |
| `useMaterial3` | `true` — техническая основа |
| `colorScheme` | `ColorScheme.fromSeed` + явные семантические цвета |
| `textTheme` | `AppTypography.textTheme(...)` |
| `scaffoldBackgroundColor` | `background` |
| `appBarTheme` | фон `background`, без elevation и tint |
| `dividerTheme` | `divider`, толщина 1 |
| `inputDecorationTheme` | `surface`, радиус 12, фиолетовый фокус |
| `filledButtonTheme` | `primary`, высота 48, радиус 16 |
| `outlinedButtonTheme` | граница `border`, радиус 16 |
| `textButtonTheme` | `primaryDeep` |
| `bottomSheetTheme` | `surface`, верхние радиусы 28 |
| `snackBarTheme` | инвертированный фон, floating |
| `popupMenuTheme` / `dialogTheme` | `surface`, радиус 16/20 |
| `chipTheme` | `surfaceMuted` / `primarySoft`, stadium |

Material-виджеты, которые не переопределены явно, получают цвета из
`ColorScheme`, построенного на брендовом seed-цвете.

## 3. Доступ к токенам

```dart
final colors = context.appColors;
```

`context.appColors` читает `Theme.of(context).extension<AppThemeColors>()`.
Если расширение отсутствует (например, виджет в изолированном тесте без
`AppTheme`), возвращается `AppThemeColors.light`, чтобы не падать.

## 4. Выбор темы

Тема хранится в `AppSettings.themeMode` (`system`, `light`, `dark`) и
сохраняется в таблице `settings` по ключу `themeMode`.

```dart
MaterialApp.router(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: settings.themeMode.toFlutterThemeMode,
  themeAnimationDuration: const Duration(milliseconds: 240),
  themeAnimationCurve: Curves.easeOutCubic,
  ...
)
```

- `system` — следует настройке ОС.
- Переключение в Settings применяется сразу, без перезапуска.
- Смена темы анимируется 240 мс.

## 5. Светлая тема

- Фон `#F7F7FA`, панель `#FAFAFA`, карточки `#FFFFFF`.
- Тонкие границы `#EEEEEE` и мягкие тени.
- Hero — светлый фиолетовый градиент `#C09AFB → #A276F2 → #7B4FD6`.

## 6. Темная тема

- Фон `#17141F`, панель `#25202F`, карточки `#302442`.
- Границы `#3A3347`, тени темнее и менее заметны.
- Hero — приглушенный градиент `#7B5BC9 → #5B3FA8 → #2E2350`.
- Финансовые цвета осветлены: доход `#6FE7B3`, расход `#FF8A99`.

## 7. Правила

1. Не использовать `Theme.of(context).brightness == Brightness.dark` для выбора
   произвольных цветов: для этого есть токены.
2. Новый цвет добавляется в `AppThemeColors` сразу для Light и Dark, затем в
   `copyWith` и `lerp`.
3. Нельзя задавать цвет виджета литералом в экране.
4. Тема не содержит данных о валюте, языке или пространстве.
5. Локаль (`ru`/`en`) и тема — независимые настройки.

## 8. Добавление нового токена

1. Добавить поле в `AppThemeColors`.
2. Заполнить в `AppThemeColors.light` и `AppThemeColors.dark`.
3. Обновить `copyWith` и `lerp`.
4. При необходимости связать с `ColorScheme`.
5. Описать в `COLOR_SYSTEM.md`.
6. Проверить контраст в обеих темах.
