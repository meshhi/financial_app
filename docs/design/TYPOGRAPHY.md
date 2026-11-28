# Типографика

## 1. Шрифт

- Семейство: **Inter**.
- Подключение: локальные TTF в `assets/fonts/`, объявлены в `pubspec.yaml`.
- Начертания: 400 Regular, 500 Medium, 600 SemiBold, 700 Bold.
- Лицензия: `assets/fonts/OFL.txt`.
- Все денежные значения используют `FontFeature.tabularFigures()`, чтобы
  разряды не «прыгали» при обновлении данных.

Fallback-шрифты платформы используются автоматически, если Inter не загрузился.
Отдельный пакет `google_fonts` не подключается: он требует сеть при первом
запуске и усложняет offline-first.

## 2. Шкала токенов

`lib/design_system/tokens/app_typography.dart`:

| Токен | Размер | Вес | Высота | Трекинг | Назначение |
| --- | --- | --- | --- | --- | --- |
| `balance` | 34 | 600 | 1.12 | −0.7 | Баланс в Hero |
| `sectionTitle` | 19 | 600 | 1.25 | −0.2 | Заголовок секции |
| `cardTitle` | 15 | 600 | 1.30 | 0 | Заголовок карточки |
| `body` | 14 | 400 | 1.40 | 0 | Основной текст |
| `caption` | 12 | 400 | 1.35 | 0 | Подписи, метаданные |
| `label` | 12 | 500 | 1.30 | 0 | Кнопки, чипы, поля |
| `amountLarge` | 20 | 600 | 1.20 | −0.2 | Крупная сумма в карточке |
| `amount` | 15 | 600 | 1.20 | 0 | Сумма в строке списка |
| `navLabel` | 11 | 500 | 1.20 | 0 | Подпись нижней навигации |
| `overline` | 11 | 600 | 1.20 | 0.6 | Надзаголовки (резерв) |

## 3. TextTheme

`AppTypography.textTheme(primary, secondary)` собирает Material `TextTheme`
из токенов. Использование:

| Стиль | Размер | Источник |
| --- | --- | --- |
| `displayLarge` | 34 | `balance` |
| `displayMedium` | 30 | `balance` |
| `displaySmall` | 26 | `sectionTitle` |
| `headlineLarge` | 24 | `sectionTitle` |
| `headlineMedium` | 22 | `sectionTitle` |
| `headlineSmall` / `titleLarge` | 19 | `sectionTitle` |
| `titleMedium` | 16 | `cardTitle` |
| `titleSmall` | 15 | `cardTitle` |
| `bodyLarge` | 16 | `body` |
| `bodyMedium` | 14 | `body` |
| `bodySmall` | 12 | `caption` (вторичный цвет) |
| `labelLarge` | 14 / 600 | `label` |
| `labelMedium` | 12 | `label` (вторичный цвет) |
| `labelSmall` | 11 / 500 | `caption` (вторичный цвет) |

## 4. Правила применения

1. Баланс на Home — только `AppTypography.balance` через `BalanceHeader`.
2. Суммы в карточках — `amountLarge`, в списках — `amount`.
3. Заголовки секций — `AppSectionHeader`, не «сырой» `Text`.
4. Подписи и метаданные — `caption` с цветом `textSecondary`.
5. Не уменьшать шрифт ниже 11 sp и не увеличивать вес ради «выразительности».
6. Длинные суммы не обрезаются вручную: используется `FittedBox` или ellipsis
   внутри компонента.
7. Один экран не вводит собственные размеры шрифта вне шкалы.

## 5. Доступность

- Приложение уважает системный масштаб текста.
- Критичные суммы (`BalanceHeader`) масштабируются вниз через `FittedBox`,
  чтобы не ломать компоновку на маленьких экранах.
- Межстрочный интервал не ниже 1.2 для читаемости мелких подписей.
- Tabular figures обязательны для всех денежных значений и итогов дня.
