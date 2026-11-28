import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di.dart';
import '../domain/analytics_service.dart';

final analyticsProvider = FutureProvider<List<CategoryTotal>>((ref) async {
  final settings = ref.watch(settingsProvider).value;
  final now = DateTime.now();
  return ref
      .watch(analyticsServiceProvider)
      .expenseByCategory(
        spaceId: settings?.activeSpaceId ?? '',
        month: DateTime.utc(now.year, now.month),
        currencyCode: settings?.defaultCurrency ?? 'RUB',
      );
});
