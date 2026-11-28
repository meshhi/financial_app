import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/recurring_rule.dart';
import '../domain/recurring_repository.dart';

class RecurringRepositoryImpl implements RecurringRepository {
  RecurringRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<RecurringRule>> watchAll({String? spaceId}) {
    final query = _db.select(_db.recurringRules);
    if (spaceId != null) {
      query.where((r) => r.spaceId.equals(spaceId));
    }
    return query.map(_mapRow).watch();
  }

  @override
  Future<List<RecurringRule>> getAll() => _db
      .select(_db.recurringRules)
      .get()
      .then((rows) => rows.map(_mapRow).toList());

  @override
  Future<List<RecurringRule>> due(DateTime now) async {
    final rows =
        await (_db.select(_db.recurringRules)..where(
              (r) =>
                  r.isActive.equals(true) &
                  r.nextRunAt.isSmallerOrEqualValue(now),
            ))
            .get();
    return rows.map(_mapRow).toList();
  }

  @override
  Future<RecurringRule?> findById(String id) async {
    final row = await (_db.select(
      _db.recurringRules,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<void> upsert(RecurringRule rule) async {
    await _db
        .into(_db.recurringRules)
        .insertOnConflictUpdate(
          RecurringRulesCompanion.insert(
            id: rule.id,
            spaceId: rule.spaceId,
            kind: rule.kind,
            sourceAccountId: Value(rule.sourceAccountId),
            targetAccountId: rule.targetAccountId,
            categoryId: Value(rule.categoryId),
            amountMinor: rule.amountMinor,
            currencyCode: rule.currencyCode,
            targetCurrencyCode: rule.targetCurrencyCode,
            rateValue: Value(rule.rateValue?.toString()),
            rateScale: Value(rule.rateScale),
            intervalCount: rule.intervalCount,
            intervalUnit: rule.intervalUnit,
            nextRunAt: rule.nextRunAt,
            endAt: Value(rule.endAt),
            isActive: Value(rule.isActive),
            createdAt: rule.createdAt,
            updatedAt: rule.updatedAt,
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    await (_db.delete(_db.recurringRules)..where((r) => r.id.equals(id))).go();
  }
}

RecurringRule _mapRow(RecurringRuleRow row) => RecurringRule(
  id: row.id,
  spaceId: row.spaceId,
  kind: row.kind,
  sourceAccountId: row.sourceAccountId,
  targetAccountId: row.targetAccountId,
  categoryId: row.categoryId,
  amountMinor: row.amountMinor,
  currencyCode: row.currencyCode,
  targetCurrencyCode: row.targetCurrencyCode,
  rateValue: row.rateValue == null ? null : BigInt.parse(row.rateValue!),
  rateScale: row.rateScale,
  intervalCount: row.intervalCount,
  intervalUnit: row.intervalUnit,
  nextRunAt: row.nextRunAt,
  endAt: row.endAt,
  isActive: row.isActive,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);
