import 'package:finance_app/app/di.dart';
import 'package:finance_app/core/domain/exchange_rate.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/currencies/domain/currency.dart';
import 'package:finance_app/features/currencies/domain/currency_repository.dart';
import 'package:finance_app/features/export/domain/export_service.dart';
import 'package:finance_app/features/export/presentation/export_screen.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/screen_test_support.dart';

class _FakeCurrencyRepository implements CurrencyRepository {
  @override
  Stream<List<Currency>> watchAll() => Stream.value(const []);

  @override
  Future<List<Currency>> getAll() async => const [];

  @override
  Future<Currency?> find(String code) async => null;

  @override
  Future<ExactRate?> referenceRate(String from, String to) async => null;

  @override
  Future<void> upsertReferenceRate(ExactRate rate) async {}
}

class _FakeExportService extends ExportService {
  _FakeExportService({this.result, this.error})
    : super(
        FakeAccountRepository(const []),
        FakeCategoryRepository(const []),
        FakeTransactionRepository(const []),
        FakeBudgetRepository(const []),
        FakeRecurringRepository(const []),
        _FakeCurrencyRepository(),
      );

  final ExportResult? result;
  final Object? error;

  @override
  Future<ExportResult> build() async {
    if (error != null) throw error!;
    return result!;
  }
}

List<Override> _overrides(_FakeExportService service) => [
  exportServiceProvider.overrideWithValue(service),
];

Future<void> _pumpExport(
  WidgetTester tester,
  _FakeExportService service,
) async {
  await tester.pumpWidget(
    buildRoutedScreenApp(
      child: const ExportScreen(),
      overrides: _overrides(service),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('успешная выгрузка показывает CSV', (tester) async {
    await _pumpExport(
      tester,
      _FakeExportService(
        result: const ExportResult('section,id\n', '{"accounts":[]}'),
      ),
    );

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) => widget is SelectableText && widget.data == 'section,id\n',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ошибка prepare export показывается без краша', (tester) async {
    await _pumpExport(
      tester,
      _FakeExportService(error: Exception('export failed')),
    );

    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Не удалось подготовить выгрузку'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
