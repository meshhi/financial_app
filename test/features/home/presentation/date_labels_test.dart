import 'dart:ui';

import 'package:finance_app/features/home/domain/home_period.dart';
import 'package:finance_app/features/home/presentation/date_labels.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 28, 12);

  testWidgets('относительные и полные даты локализуются', (tester) async {
    final ru = await AppLocalizations.delegate.load(const Locale('ru'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));

    expect(formatDayLabel(now, now, ru), 'Сегодня');
    expect(
      formatDayLabel(now.subtract(const Duration(days: 1)), now, ru),
      'Вчера',
    );
    expect(formatDayLabel(now, now, en), 'Today');
    expect(
      formatDayLabel(DateTime(2026, 11, 26), now, en),
      contains('Thursday'),
    );
    expect(
      formatDayLabel(DateTime(2026, 11, 26), now, ru).toLowerCase(),
      contains('четверг'),
    );
  });

  test('название периода зависит от локали', () {
    expect(
      HomePeriod.thisMonth.label(now, locale: 'ru').toLowerCase(),
      contains('ноябрь'),
    );
    expect(
      HomePeriod.thisMonth.label(now, locale: 'en').toLowerCase(),
      contains('november'),
    );
    expect(
      HomePeriod.lastMonth.label(now, locale: 'ru').toLowerCase(),
      contains('октябрь'),
    );
  });
}
