import 'package:drift/drift.dart';

import 'converters.dart';

@DataClassName('SpaceRow')
class Spaces extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text().map(const SpaceKindConverter())();
  TextColumn get name => text()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CurrencyRow')
class Currencies extends Table {
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get symbol => text()();
  IntColumn get decimalDigits => integer()();

  @override
  Set<Column> get primaryKey => {code};
}

@DataClassName('AccountRow')
@TableIndex.sql(
  'CREATE INDEX accounts_space_archived ON accounts (space_id, is_archived)',
)
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get name => text()();
  TextColumn get type => text().map(const AccountTypeConverter())();
  TextColumn get currencyCode => text().references(Currencies, #code)();
  TextColumn get initialBalanceMinor => text().map(const BigIntConverter())();
  TextColumn get note => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryRow')
@TableIndex.sql(
  'CREATE INDEX categories_space_kind ON categories (space_id, kind)',
)
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get name => text()();
  TextColumn get kind => text().map(const TransactionKindConverter())();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RecurringRuleRow')
@TableIndex.sql(
  'CREATE INDEX recurring_due ON recurring_rules (is_active, next_run_at)',
)
class RecurringRules extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get kind => text().map(const TransactionKindConverter())();
  @ReferenceName('sourceAccountRules')
  TextColumn get sourceAccountId =>
      text().nullable().references(Accounts, #id)();
  @ReferenceName('targetAccountRules')
  TextColumn get targetAccountId => text().references(Accounts, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get amountMinor => text().map(const BigIntConverter())();
  @ReferenceName('sourceCurrencyRules')
  TextColumn get currencyCode => text().references(Currencies, #code)();
  @ReferenceName('targetCurrencyRules')
  TextColumn get targetCurrencyCode => text().references(Currencies, #code)();
  TextColumn get rateValue => text().nullable()();
  IntColumn get rateScale => integer().nullable()();
  IntColumn get intervalCount => integer()();
  TextColumn get intervalUnit => text().map(const RecurringUnitConverter())();
  DateTimeColumn get nextRunAt => dateTime()();
  DateTimeColumn get endAt => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransactionRow')
@TableIndex.sql(
  'CREATE INDEX transactions_space_date ON transactions (space_id, occurred_at)',
)
@TableIndex.sql(
  'CREATE INDEX transactions_category ON transactions (category_id)',
)
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get kind => text().map(const TransactionKindConverter())();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get sourceCurrencyCode => text().nullable()();
  TextColumn get rateValue => text().nullable()();
  IntColumn get rateScale => integer().nullable()();
  TextColumn get recurringRuleId =>
      text().nullable().references(RecurringRules, #id)();
  TextColumn get occurrenceKey => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PostingRow')
@TableIndex.sql('CREATE INDEX postings_account ON postings (account_id)')
@TableIndex.sql(
  'CREATE INDEX postings_transaction ON postings (transaction_id)',
)
class Postings extends Table {
  TextColumn get id => text()();
  TextColumn get transactionId => text().references(Transactions, #id)();
  TextColumn get accountId => text().references(Accounts, #id)();
  TextColumn get amountMinor => text().map(const BigIntConverter())();
  IntColumn get effect => integer().map(const PostingEffectConverter())();
  TextColumn get currencyCode => text().references(Currencies, #code)();
  TextColumn get sourceAmountMinor => text().nullable()();
  TextColumn get sourceCurrencyCode => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ExchangeRateRow')
class ExchangeRates extends Table {
  @ReferenceName('baseRate')
  TextColumn get baseCode => text().references(Currencies, #code)();
  @ReferenceName('quoteRate')
  TextColumn get quoteCode => text().references(Currencies, #code)();
  TextColumn get rateValue => text()();
  IntColumn get rateScale => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {baseCode, quoteCode};
}

@DataClassName('BudgetRow')
@TableIndex.sql(
  'CREATE INDEX budgets_period ON budgets (space_id, period_month)',
)
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get periodMonth => text()();
  TextColumn get amountMinor => text().map(const BigIntConverter())();
  TextColumn get currencyCode => text().references(Currencies, #code)();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
