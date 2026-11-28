import 'package:material_ui/material_ui.dart';

import '../../shared/formatters/money_formatter.dart';
import '../tokens/app_typography.dart';

/// Денежная сумма с точным форматированием и tabular figures.
class MoneyAmount extends StatelessWidget {
  const MoneyAmount({
    super.key,
    required this.minor,
    required this.currencyCode,
    required this.decimalDigits,
    this.style,
    this.color,
    this.prefix,
    this.showCurrency = true,
  });

  final BigInt minor;
  final String currencyCode;
  final int decimalDigits;
  final TextStyle? style;
  final Color? color;
  final String? prefix;
  final bool showCurrency;

  @override
  Widget build(BuildContext context) {
    var text = formatMinor(minor, currencyCode, decimalDigits);
    if (!showCurrency) {
      text = text.replaceAll(' $currencyCode', '');
    }
    if (prefix != null) {
      text = '$prefix$text';
    }
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.end,
      style: (style ?? AppTypography.amount).copyWith(color: color),
    );
  }
}
