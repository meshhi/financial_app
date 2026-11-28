enum RecurringIntervalUnit { day, month }

extension RecurringIntervalUnitX on RecurringIntervalUnit {
  String get label => this == RecurringIntervalUnit.day ? 'день' : 'месяц';
}
