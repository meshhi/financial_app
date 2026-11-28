import 'package:intl/intl.dart';

/// Период, за который Home считает доходы и расходы.
enum HomePeriod { thisMonth, lastMonth }

class HomePeriodRange {
  const HomePeriodRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  bool contains(DateTime value) =>
      !value.isBefore(start) && !value.isAfter(end);
}

extension HomePeriodX on HomePeriod {
  int get _monthOffset => this == HomePeriod.thisMonth ? 0 : 1;

  HomePeriodRange range(DateTime now) {
    final start = DateTime(now.year, now.month - _monthOffset);
    final nextMonth = DateTime(now.year, now.month - _monthOffset + 1);
    return HomePeriodRange(
      start: start,
      end: nextMonth.subtract(const Duration(milliseconds: 1)),
    );
  }

  String label(DateTime now, {String locale = 'ru'}) {
    final month = DateTime(now.year, now.month - _monthOffset);
    final formatted = DateFormat('LLLL y', locale).format(month);
    return formatted.isEmpty
        ? formatted
        : formatted[0].toUpperCase() + formatted.substring(1);
  }
}
