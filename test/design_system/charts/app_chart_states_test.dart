import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

ChartData _data() => ChartData(
  series: [
    ChartSeries(
      id: 'income',
      label: 'Доходы',
      currencyCode: 'RUB',
      decimalDigits: 2,
      points: [
        ChartPoint(label: 'Янв', minor: BigInt.from(100)),
        ChartPoint(label: 'Фев', minor: BigInt.from(250)),
        ChartPoint(label: 'Мар', minor: BigInt.from(175)),
      ],
    ),
  ],
);

Widget _harness(Widget child, {String locale = 'ru'}) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: Locale(locale),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: Scaffold(
      body: Center(child: SizedBox(width: 400, child: child)),
    ),
  );
}

void main() {
  late AppLocalizations ru;

  setUpAll(() async {
    ru = await AppLocalizations.delegate.load(const Locale('ru'));
  });

  testWidgets('Loading показывает skeleton и не рисует осей', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppChart(
          type: ChartType.line,
          state: ChartState.loading(),
          height: 220,
        ),
      ),
    );

    expect(find.byType(AppSkeleton), findsWidgets);
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('Empty использует локализованные тексты по умолчанию', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const AppChart(
          type: ChartType.line,
          state: ChartState.empty(),
          height: 220,
        ),
      ),
    );

    expect(find.text('Нет данных для графика'), findsOneWidget);
    expect(find.text('За выбранный период нечего показать.'), findsOneWidget);
    expect(find.byType(AppEmptyState), findsOneWidget);
  });

  testWidgets('Empty принимает тексты экрана', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppChart(
          type: ChartType.line,
          state: ChartState.empty(
            title: 'Пока нет операций',
            message: 'Добавьте первую операцию.',
          ),
          height: 220,
        ),
      ),
    );

    expect(find.text('Пока нет операций'), findsOneWidget);
    expect(find.text('Добавьте первую операцию.'), findsOneWidget);
  });

  testWidgets('NotApplicable не рисует осей и типов графиков', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppChart(
          type: ChartType.line,
          state: ChartState.notApplicable(),
          height: 220,
        ),
      ),
    );

    expect(find.text('График недоступен'), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);
    expect(find.byType(BarChart), findsNothing);
    expect(find.byType(PieChart), findsNothing);
  });

  testWidgets('Error показывает сообщение, детали и повтор', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.line,
          state: ChartState.error(
            details: 'Нет связи с базой',
            onRetry: () => retried++,
          ),
          height: 220,
        ),
      ),
    );

    expect(find.text('Не удалось построить график'), findsOneWidget);
    expect(find.text('Нет связи с базой'), findsOneWidget);

    await tester.tap(find.text(ru.commonRetry));
    await tester.pump();

    expect(retried, 1);
  });

  testWidgets('Error принимает текст экрана', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppChart(
          type: ChartType.line,
          state: ChartState.error(message: 'Ошибка аналитики'),
          height: 220,
        ),
      ),
    );

    expect(find.text('Ошибка аналитики'), findsOneWidget);
  });

  testWidgets('Disabled показывает данные, но не монтирует жесты', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.line,
          state: ChartState.disabled(_data()),
          height: 220,
        ),
      ),
    );

    expect(find.byType(LineChart), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppChart),
        matching: find.byType(RawGestureDetector),
      ),
      findsNothing,
    );

    await tester.tapAt(tester.getCenter(find.byType(LineChart)));
    await tester.pump();
    expect(find.textContaining('2,50 RUB'), findsNothing);
  });

  testWidgets('нарушение контракта Donut показывается как Error', (
    tester,
  ) async {
    final data = ChartData(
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

    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.donut,
          state: ChartState.data(data),
          height: 220,
        ),
      ),
    );

    expect(find.text('Данные графика некорректны'), findsOneWidget);
    expect(find.text('Donut показывает одну серию'), findsOneWidget);
    expect(find.byType(PieChart), findsNothing);
  });

  testWidgets('пустая серия в состоянии data даёт Empty, а не исключение', (
    tester,
  ) async {
    final data = ChartData(
      series: [
        ChartSeries(
          id: 'empty',
          label: 'Пусто',
          currencyCode: 'RUB',
          decimalDigits: 2,
          points: [],
        ),
      ],
    );

    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.bar,
          state: ChartState.data(data),
          height: 220,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Нет данных для графика'), findsOneWidget);
  });

  testWidgets('предупреждение экрана выводится над графиком', (tester) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.line,
          state: ChartState.data(
            _data(),
            warning: 'Часть счетов не сконвертирована',
          ),
          height: 220,
        ),
      ),
    );

    expect(find.text('Часть счетов не сконвертирована'), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);
  });

  testWidgets('английская локаль переводит состояния', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppChart(
          type: ChartType.line,
          state: ChartState.empty(),
          height: 220,
        ),
        locale: 'en',
      ),
    );

    expect(find.text('No data for the chart'), findsOneWidget);
    expect(
      find.text('There is nothing to show for the selected period.'),
      findsOneWidget,
    );
  });
}
