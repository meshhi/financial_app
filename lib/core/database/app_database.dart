import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

import '../domain/account_role.dart';
import '../domain/posting_effect.dart';
import '../domain/recurring.dart';
import '../domain/space.dart';
import '../domain/transaction_kind.dart';
import 'converters.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Spaces,
    Currencies,
    Accounts,
    Categories,
    RecurringRules,
    Transactions,
    Postings,
    ExchangeRates,
    Budgets,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'finance_app'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onCreate: (m) async {
      await m.createAll();
      await _seed();
    },
    onUpgrade: (m, from, to) async {
      // Будущие миграции добавляются упорядоченными шагами без удаления данных.
    },
  );

  Future<void> _seed() async {
    final now = DateTime.now().toUtc();
    for (final currency in _seedCurrencies) {
      await into(currencies).insert(
        CurrenciesCompanion.insert(
          code: currency.$1,
          name: currency.$2,
          symbol: currency.$3,
          decimalDigits: currency.$4,
        ),
      );
    }
    await into(spaces).insert(
      SpacesCompanion.insert(
        id: const Uuid().v4(),
        kind: SpaceKind.personal,
        name: 'Личные финансы',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await into(settings)
        .insert(SettingsCompanion.insert(key: 'defaultCurrency', value: 'RUB'));
    await into(settings)
        .insert(SettingsCompanion.insert(key: 'themeMode', value: 'system'));
    await into(settings)
        .insert(SettingsCompanion.insert(key: 'locale', value: 'system'));
  }
}

const _seedCurrencies = <(String, String, String, int)>[
  ('RUB', 'Российский рубль', '₽', 2),
  ('USD', 'Доллар США', r'$', 2),
  ('EUR', 'Евро', '€', 2),
  ('GBP', 'Фунт стерлингов', '£', 2),
  ('JPY', 'Японская йена', '¥', 0),
  ('KZT', 'Казахстанский тенге', '₸', 2),
  ('TRY', 'Турецкая лира', '₺', 2),
];
