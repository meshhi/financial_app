import 'package:finance_app/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _harness(Widget child, {String locale = 'ru'}) {
  return MaterialApp(
    locale: Locale(locale),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('Balance showing MoneyAmount uses locale separators', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        MoneyAmount(
          minor: BigInt.from(123456),
          currencyCode: 'RUB',
          decimalDigits: 2,
          locale: 'ru',
        ),
      ),
    );

    expect(find.text('1 234,56 RUB'), findsOneWidget);
  });

  testWidgets('MoneyAmount uses en separators when locale is en', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        MoneyAmount(
          minor: BigInt.from(123456),
          currencyCode: 'USD',
          decimalDigits: 2,
          locale: 'en',
        ),
        locale: 'en',
      ),
    );

    expect(find.text('1,234.56 USD'), findsOneWidget);
  });

  testWidgets('MoneyAmount can hide currency and add prefix', (tester) async {
    await tester.pumpWidget(
      _harness(
        MoneyAmount(
          minor: BigInt.from(123456),
          currencyCode: 'RUB',
          decimalDigits: 2,
          locale: 'ru',
          prefix: '+',
          showCurrency: false,
        ),
      ),
    );

    expect(find.text('+1 234,56'), findsOneWidget);
  });
}
