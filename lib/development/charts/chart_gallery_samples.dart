import 'package:finance_app/design_system/design_system.dart';

/// Статические данные для демонстрации набора графиков.
///
/// Демонстрация не подключена к маршрутам и не читает базу: все суммы и
/// подписи заданы здесь, чтобы визуально проверить состояния и типы.
abstract final class ChartGallerySamples {
  static const List<String> _months = [
    'Янв',
    'Фев',
    'Мар',
    'Апр',
    'Май',
    'Июн',
    'Июл',
    'Авг',
    'Сен',
    'Окт',
    'Ноя',
    'Дек',
  ];

  static ChartData line() => ChartData(
    periodLabel: '2026',
    series: [
      ChartSeries(
        id: 'income',
        label: 'Доходы',
        currencyCode: 'RUB',
        decimalDigits: 2,
        tone: ChartSeriesTone.income,
        points: [
          for (var index = 0; index < _months.length; index++)
            ChartPoint(
              label: _months[index],
              minor: BigInt.from(12000000 + index * 950000),
            ),
        ],
      ),
    ],
  );

  static ChartData area() => ChartData(
    periodLabel: '2026',
    series: [
      ChartSeries(
        id: 'expense',
        label: 'Расходы',
        currencyCode: 'RUB',
        decimalDigits: 2,
        tone: ChartSeriesTone.expense,
        points: [
          for (var index = 0; index < _months.length; index++)
            ChartPoint(
              label: _months[index],
              minor: BigInt.from(7800000 + (index % 4) * 640000),
            ),
        ],
      ),
    ],
  );

  static ChartData bar() => ChartData(
    periodLabel: '2026',
    series: [
      ChartSeries(
        id: 'income',
        label: 'Доходы',
        currencyCode: 'RUB',
        decimalDigits: 2,
        tone: ChartSeriesTone.income,
        points: [
          for (final month in _months)
            ChartPoint(label: month, minor: BigInt.from(12000000)),
        ],
      ),
      ChartSeries(
        id: 'expense',
        label: 'Расходы',
        currencyCode: 'RUB',
        decimalDigits: 2,
        tone: ChartSeriesTone.expense,
        points: [
          for (final month in _months)
            ChartPoint(label: month, minor: BigInt.from(7800000)),
        ],
      ),
    ],
  );

  static ChartData donut() => ChartData(
    periodLabel: 'Ноябрь 2026',
    series: [
      ChartSeries(
        id: 'categories',
        label: 'Категории',
        currencyCode: 'RUB',
        decimalDigits: 2,
        points: [
          ChartPoint(label: 'Продукты', minor: BigInt.from(3200000)),
          ChartPoint(label: 'Транспорт', minor: BigInt.from(1400000)),
          ChartPoint(label: 'Жильё', minor: BigInt.from(2600000)),
          ChartPoint(label: 'Развлечения', minor: BigInt.from(900000)),
        ],
      ),
    ],
  );

  /// 31 категория: проверка прореживания подписей и ширины столбцов.
  static ChartData manyPoints() => ChartData(
    periodLabel: 'Октябрь 2026',
    series: [
      ChartSeries(
        id: 'daily',
        label: 'Расходы',
        currencyCode: 'RUB',
        decimalDigits: 2,
        points: [
          for (var day = 1; day <= 31; day++)
            ChartPoint(
              label: '$day',
              minor: BigInt.from(120000 + (day % 5) * 30000),
            ),
        ],
      ),
    ],
  );

  /// Неполная конвертация: экран передаёт предупреждение уже локализованным.
  static ChartData twoCurrencies() => ChartData(
    periodLabel: 'Ноябрь 2026',
    series: [
      ChartSeries(
        id: 'rub',
        label: 'Счёт в рублях',
        currencyCode: 'RUB',
        decimalDigits: 2,
        points: [
          for (final month in _months.take(6))
            ChartPoint(label: month, minor: BigInt.from(1500000)),
        ],
      ),
      ChartSeries(
        id: 'usd',
        label: 'Счёт в долларах',
        currencyCode: 'USD',
        decimalDigits: 2,
        points: [
          for (final month in _months.take(6))
            ChartPoint(label: month, minor: BigInt.from(18000)),
        ],
      ),
    ],
  );

  static ChartData invalidDonut() => ChartData(
    series: [
      ChartSeries(
        id: 'a',
        label: 'Первая',
        currencyCode: 'RUB',
        decimalDigits: 2,
        points: [ChartPoint(label: 'А', minor: BigInt.from(100))],
      ),
      ChartSeries(
        id: 'b',
        label: 'Вторая',
        currencyCode: 'RUB',
        decimalDigits: 2,
        points: [ChartPoint(label: 'Б', minor: BigInt.from(200))],
      ),
    ],
  );
}
