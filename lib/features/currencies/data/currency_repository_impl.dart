import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/exchange_rate.dart';
import '../domain/currency.dart';
import '../domain/currency_repository.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  CurrencyRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Currency>> watchAll() => (_db.select(
    _db.currencies,
  )..orderBy([(c) => OrderingTerm.asc(c.code)])).map(_mapRow).watch();

  @override
  Future<List<Currency>> getAll() => _db
      .select(_db.currencies)
      .get()
      .then((rows) => rows.map(_mapRow).toList());

  @override
  Future<Currency?> find(String code) async {
    final row = await (_db.select(
      _db.currencies,
    )..where((c) => c.code.equals(code))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<ExactRate?> referenceRate(String from, String to) async {
    if (from == to) {
      return ExactRate.identity(from);
    }
    final row =
        await (_db.select(_db.exchangeRates)
              ..where((r) => r.baseCode.equals(from) & r.quoteCode.equals(to)))
            .getSingleOrNull();
    if (row == null) {
      return null;
    }
    return ExactRate(
      fromCode: from,
      toCode: to,
      value: BigInt.parse(row.rateValue),
      scale: row.rateScale,
    );
  }

  @override
  Future<void> upsertReferenceRate(ExactRate rate) async {
    await _db
        .into(_db.exchangeRates)
        .insertOnConflictUpdate(
          ExchangeRatesCompanion.insert(
            baseCode: rate.fromCode,
            quoteCode: rate.toCode,
            rateValue: rate.value.toString(),
            rateScale: rate.scale,
            updatedAt: DateTime.now().toUtc(),
          ),
        );
    await _db
        .into(_db.exchangeRates)
        .insertOnConflictUpdate(
          ExchangeRatesCompanion.insert(
            baseCode: rate.toCode,
            quoteCode: rate.fromCode,
            rateValue: _inverseValue(rate.value, rate.scale).toString(),
            rateScale: 9,
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }

  BigInt _inverseValue(BigInt value, int scale) {
    final scaled =
        BigInt.from(10).pow(18) ~/ (value * BigInt.from(10).pow(9 - scale));
    return scaled > BigInt.zero ? scaled : BigInt.one;
  }
}

Currency _mapRow(CurrencyRow row) => Currency(
  code: row.code,
  name: row.name,
  symbol: row.symbol,
  decimalDigits: row.decimalDigits,
);
