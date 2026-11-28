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
    required this.locale,
    this.style,
    this.color,
    this.prefix,
    this.showCurrency = true,
  });

  final BigInt minor;
  final String currencyCode;
  final int decimalDigits;
  final String locale;
  final TextStyle? style;
  final Color? color;
  final String? prefix;
  final bool showCurrency;

  @override
  Widget build(BuildContext context) {
    var text = formatMinor(minor, currencyCode, decimalDigits, locale: locale);
    if (!showCurrency && text.endsWith(' $currencyCode')) {
      text = text.substring(0, text.length - currencyCode.length - 1);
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
