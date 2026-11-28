import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/error_labels.dart';
import 'analytics_controller.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final totals = ref.watch(analyticsProvider);
    final currencies = ref.watch(currenciesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsTitle)),
      body: totals.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text(localizedError(error, l10n))),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.analyticsNoExpenses));
          }
          final max = items.first.amountMinor;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              final digits = digitsFor(currencies, item.currencyCode);
              final share = max == BigInt.zero
                  ? 0.0
                  : item.amountMinor.toDouble() / max.toDouble();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.categoryId == null
                              ? l10n.categoryNone
                              : item.label,
                        ),
                      ),
                      Text(
                        formatMinor(
                          item.amountMinor,
                          item.currencyCode,
                          digits,
                          locale: l10n.localeName,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: share.clamp(0.0, 1.0),
                      minHeight: 8,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
