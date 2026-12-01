import 'package:finance_app/design_system/charts/chart_style.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ChartPalette', () {
    testWidgets('порядок фиксирован и повторяется по кругу', (tester) async {
      late List<Color> palette;
      late AppThemeColors colors;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              colors = context.appColors;
              palette = [
                for (var index = 0; index < 6; index++)
                  ChartPalette.resolve(context, index: index),
              ];
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(palette[0], colors.primary);
      expect(palette[1], colors.orange);
      expect(palette[2], colors.blue);
      expect(palette[3], colors.primaryDeep);
      expect(palette[4], colors.primary);
      expect(palette[5], colors.orange);
    });

    testWidgets('income и expense применяются только по tone', (tester) async {
      late Color income;
      late Color expense;
      late Color incomeByIndex;
      late Color expenseByIndex;
      late AppThemeColors colors;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              colors = context.appColors;
              income = ChartPalette.resolve(
                context,
                index: 2,
                tone: ChartSeriesTone.income,
              );
              expense = ChartPalette.resolve(
                context,
                index: 2,
                tone: ChartSeriesTone.expense,
              );
              incomeByIndex = ChartPalette.resolve(context, index: 0);
              expenseByIndex = ChartPalette.resolve(context, index: 1);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(income, colors.income);
      expect(expense, colors.expense);
      expect(incomeByIndex, colors.primary);
      expect(expenseByIndex, colors.orange);
    });

    testWidgets('Disabled приглушает только цвет серии до alpha 0.45', (
      tester,
    ) async {
      late Color disabled;
      late Color enabled;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              enabled = ChartPalette.resolve(context, index: 1);
              disabled = ChartPalette.resolveDisabled(context, index: 1);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(disabled.a, closeTo(0.45, 0.001));
      expect(disabled.r, closeTo(enabled.r, 0.001));
      expect(disabled.g, closeTo(enabled.g, 0.001));
      expect(disabled.b, closeTo(enabled.b, 0.001));
    });
  });

  group('ChartBarLayout', () {
    const plotWidth = 320 - 32 - 4.5;

    test('столбцы одной категории не пересекаются на 320 dp', () {
      final layout = ChartBarLayout.compute(
        plotWidth: plotWidth,
        categories: 31,
        series: 3,
      );
      expect(layout.isValid, isTrue);
      expect(layout.barWidth, greaterThanOrEqualTo(ChartStyle.minBarWidth));
      expect(layout.groupsSpace, greaterThanOrEqualTo(0));
      expect(
        layout.groupWidth + layout.groupsSpace,
        closeTo(layout.slotWidth, 0.0001),
      );

      for (var category = 0; category < 31; category++) {
        final spans = layout.barSpans(category, 3);
        expect(spans.length, 3);
        for (var index = 0; index < spans.length; index++) {
          expect(spans[index].left, lessThan(spans[index].right));
          expect(spans[index].left, greaterThanOrEqualTo(0));
          expect(spans[index].right, lessThanOrEqualTo(plotWidth));
          if (index > 0) {
            expect(
              spans[index].left,
              greaterThanOrEqualTo(spans[index - 1].right - 0.0001),
            );
          }
        }
      }
    });

    test('столбцы центрируются в своём слоте', () {
      final layout = ChartBarLayout.compute(
        plotWidth: plotWidth,
        categories: 4,
        series: 2,
      );
      for (var category = 0; category < 4; category++) {
        final spans = layout.barSpans(category, 2);
        final center = (spans.first.left + spans.last.right) / 2;
        expect(center, closeTo((category + 0.5) * layout.slotWidth, 0.0001));
      }
    });

    test('вырожденные размеры не дают отрицательной ширины', () {
      final layout = ChartBarLayout.compute(
        plotWidth: 0,
        categories: 0,
        series: 0,
      );
      expect(layout.isValid, isFalse);
      expect(layout.barWidth, 0);
      expect(layout.groupWidth, 0);
    });
  });

  group('ChartGeometry', () {
    const geometry = ChartGeometry(
      plotLeft: 40,
      plotTop: 4.5,
      plotRight: 395.5,
      plotBottom: 200,
    );

    test('индекс и координата точки согласованы', () {
      expect(geometry.xForIndex(0, 3), 40);
      expect(geometry.xForIndex(2, 3), 395.5);
      expect(geometry.xForIndex(1, 3), closeTo(217.75, 0.0001));
      expect(geometry.indexAt(217.75, 3), 1);
      expect(geometry.indexAt(40, 3), 0);
      expect(geometry.indexAt(395.5, 3), 2);
    });

    test('единственная точка ставится по центру', () {
      expect(geometry.xForIndex(0, 1), closeTo(217.75, 0.0001));
      expect(geometry.indexAt(0, 1), 0);
    });

    test('отношение 0..1 переводится в координату снизу вверх', () {
      expect(geometry.yForRatio(0), 200);
      expect(geometry.yForRatio(1), 4.5);
      expect(geometry.yForRatio(0.5), closeTo(102.25, 0.0001));
      expect(geometry.yForRatio(2), 4.5);
      expect(geometry.yForRatio(-1), 200);
    });
  });

  group('ChartMotion', () {
    test('длительность 200 мс и отключение при reduced motion', () {
      expect(
        ChartMotion.durationFor(disableAnimations: false),
        ChartMotion.duration,
      );
      expect(ChartMotion.duration.inMilliseconds, 200);
      expect(ChartMotion.durationFor(disableAnimations: true), Duration.zero);
    });
  });

  group('ChartDonutGeometry', () {
    test('hit-test различает секторы и промах в центр', () {
      final geometry = ChartDonutGeometry.resolve(const Size(200, 200));
      final shares = [BigInt.from(100), BigInt.from(100)];
      final radius = (geometry.innerRadius + geometry.outerRadius) / 2;

      expect(geometry.hitTest(geometry.center + Offset(radius, 0), shares), 0);
      expect(geometry.hitTest(geometry.center + Offset(-radius, 0), shares), 1);
      expect(geometry.hitTest(geometry.center, shares), isNull);
      expect(
        geometry.hitTest(
          geometry.center + Offset(geometry.outerRadius + 10, 0),
          shares,
        ),
        isNull,
      );
      expect(radius, greaterThan(0));
      expect(geometry.innerRadius, lessThan(geometry.outerRadius));
    });
  });
}
