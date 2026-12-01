import 'package:finance_app/design_system/charts/chart_style.dart';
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
      ],
    ),
  ],
);

Widget _harness(Widget child, {bool disableAnimations = false}) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('ru'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: disableAnimations),
      child: child!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('durationOf из контекста графика равен 200 мс', (tester) async {
    late Duration duration;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            duration = ChartMotion.durationOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(duration, const Duration(milliseconds: 200));
    expect(ChartMotion.curve, Curves.easeOut);
  });

  testWidgets('при disableAnimations durationOf равен Duration.zero', (
    tester,
  ) async {
    late Duration duration;

    await tester.pumpWidget(
      _harness(
        Builder(
          builder: (context) {
            duration = ChartMotion.durationOf(context);
            return const SizedBox.shrink();
          },
        ),
        disableAnimations: true,
      ),
    );

    expect(duration, Duration.zero);
  });

  testWidgets('первый кадр без анимации не бросает', (tester) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.line,
          state: ChartState.data(_data()),
          height: 240,
        ),
        disableAnimations: true,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(LineChart), findsOneWidget);
  });
}
