import 'package:finance_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Подпись дня для группировки операций.
String formatDayLabel(DateTime date, DateTime now, AppLocalizations l10n) {
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final difference = today.difference(target).inDays;
  if (difference == 0) return l10n.dateToday;
  if (difference == 1) return l10n.dateYesterday;

  final formatted = DateFormat(
    'EEEE, d MMMM y',
    l10n.localeName,
  ).format(target);
  return _capitalize(formatted);
}

String _capitalize(String value) =>
    value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);
