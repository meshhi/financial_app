import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/home/presentation/add_transaction_sheet.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget buildSheetApp({
  required ThemeData theme,
  required String locale,
  required Future<void> Function(BuildContext context) onOpen,
}) {
  return MaterialApp(
    theme: theme,
    locale: Locale(locale),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => onOpen(context),
          child: const Text('open'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Bottom Sheet показывает три действия и возвращает тип', (
    tester,
  ) async {
    TransactionKind? selected;

    await tester.pumpWidget(
      buildSheetApp(
        theme: AppTheme.light,
        locale: 'ru',
        onOpen: (context) async =>
            selected = await showAddTransactionSheet(context),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Новая операция'), findsOneWidget);
    expect(find.text('Доход'), findsOneWidget);
    expect(find.text('Расход'), findsOneWidget);
    expect(find.text('Перевод'), findsOneWidget);

    await tester.tap(find.text('Расход'));
    await tester.pumpAndSettle();

    expect(selected, TransactionKind.expense);
    expect(find.text('Новая операция'), findsNothing);
  });

  testWidgets('Bottom Sheet возвращает Перевод', (tester) async {
    TransactionKind? selected;

    await tester.pumpWidget(
      buildSheetApp(
        theme: AppTheme.dark,
        locale: 'ru',
        onOpen: (context) async =>
            selected = await showAddTransactionSheet(context),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Перевод'));
    await tester.pumpAndSettle();

    expect(selected, TransactionKind.transfer);
  });

  testWidgets('Bottom Sheet локализуется на английский', (tester) async {
    TransactionKind? selected;

    await tester.pumpWidget(
      buildSheetApp(
        theme: AppTheme.light,
        locale: 'en',
        onOpen: (context) async =>
            selected = await showAddTransactionSheet(context),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('New transaction'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Expense'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);

    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(selected, TransactionKind.income);
  });
}
