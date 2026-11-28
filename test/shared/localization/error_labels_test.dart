import 'dart:ui';

import 'package:finance_app/core/domain/finance_failure.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:finance_app/shared/localization/error_labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('доменные ошибки показываются на текущем языке', (tester) async {
    final ru = await AppLocalizations.delegate.load(const Locale('ru'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));

    const notFound = NotFoundFailure('Операция не найдена');
    expect(localizedError(notFound, ru), 'Операция не найдена');
    expect(localizedError(notFound, en), 'Transaction not found');

    const invariant = InvariantFailure('Перевод имеет ровно две проводки');
    expect(
      localizedError(invariant, en),
      'A transfer has exactly two postings',
    );

    final noRate = CurrencyMismatchFailure('Нет курса RUB → USD для суммы 100');
    expect(localizedError(noRate, en), 'No exchange rate RUB → USD');
    expect(localizedError(noRate, ru), 'Нет курса RUB → USD');

    final badRate = FormatException('Некорректное значение курса: abc');
    expect(localizedError(badRate, en), 'Invalid exchange rate: abc');
  });
}
