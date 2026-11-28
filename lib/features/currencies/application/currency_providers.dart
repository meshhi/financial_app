import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di.dart';
import '../domain/currency.dart';

final currenciesProvider = StreamProvider<List<Currency>>((ref) {
  return ref.watch(currencyRepositoryProvider).watchAll();
});
