import 'dart:convert';
import 'dart:io';

import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('русский и английский ARB содержат одинаковые ключи', () {
    final en = _arb('en');
    final ru = _arb('ru');
    final enKeys = en.keys.where((key) => !key.startsWith('@')).toSet();
    final ruKeys = ru.keys.where((key) => !key.startsWith('@')).toSet();
    expect(ruKeys.difference(enKeys), isEmpty);
    expect(enKeys.difference(ruKeys), isEmpty);
  });

  test('fallback-локаль — английский', () {
    expect(AppLocalizations.supportedLocales.first, const Locale('en'));
    expect(AppLocalizations.supportedLocales, contains(const Locale('ru')));
  });

  test('plural-формы загружаются для обеих локалей', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final ru = await AppLocalizations.delegate.load(const Locale('ru'));

    expect(en.recurringCreatedSnackbar(1), 'Created 1 transaction');
    expect(ru.recurringCreatedSnackbar(1), contains('1 операция'));
    expect(ru.recurringCreatedSnackbar(3), contains('3 операции'));
    expect(ru.recurringCreatedSnackbar(11), contains('11 операций'));
    expect(en.homeUnconvertedWarning(0), 'Missing exchange rates');
    expect(ru.homeUnconvertedWarning(0), 'Нет курсов валют');
  });
}
