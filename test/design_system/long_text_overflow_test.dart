import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('ru'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('длинные суммы не переполняют строки на экране 320 dp', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const longAmount = '1 234 567 890 123 456,78 ₽';
    await tester.pumpWidget(
      _wrap(
        const Column(
          children: [
            TransactionListItem(
              title: 'Очень длинное название операции с описанием',
              subtitle: 'Категория с длинным названием',
              icon: Icons.shopping_cart_outlined,
              accentColor: Color(0xFF6750A4),
              amount: longAmount,
            ),
            AccountCard(
              title: 'Очень длинное название счета',
              subtitle: 'Банковский счет',
              icon: Icons.account_balance_outlined,
              accentColor: Color(0xFF6750A4),
              amount: longAmount,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
