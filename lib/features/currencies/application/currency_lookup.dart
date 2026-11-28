import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/currency.dart';

int digitsFor(AsyncValue<List<Currency>> currencies, String code) {
  final list = currencies.value;
  if (list == null) return 2;
  for (final currency in list) {
    if (currency.code == code) return currency.decimalDigits;
  }
  return 2;
}
