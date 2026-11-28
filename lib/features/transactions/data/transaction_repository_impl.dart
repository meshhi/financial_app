import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/posting.dart';
import '../domain/transaction_record.dart';
import '../domain/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<TransactionRecord>> watchAll({
    String? spaceId,
    int? limit,
  }) async* {
    final query = _db.select(_db.transactions);
    if (spaceId != null) {
      query.where((t) => t.spaceId.equals(spaceId));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    if (limit != null) {
      query.limit(limit);
    }
    await for (final rows in query.watch()) {
      yield await _assemble(rows);
    }
  }

  @override
  Future<List<TransactionRecord>> getAll() async =>
      _assemble(await _db.select(_db.transactions).get());

  @override
  Future<TransactionRecord?> findById(String id) async {
    final row = await (_db.select(
      _db.transactions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) {
      return null;
    }
    final records = await _assemble([row]);
    return records.singleOrNull;
  }

  @override
  Future<List<TransactionRecord>> findBetween(
    DateTime from,
    DateTime to, {
    String? spaceId,
    String? categoryId,
  }) async {
    final query = _db.select(_db.transactions)
      ..where(
        (t) =>
            t.occurredAt.isBiggerOrEqualValue(from) &
            t.occurredAt.isSmallerOrEqualValue(to),
      );
    if (spaceId != null) {
      query.where((t) => t.spaceId.equals(spaceId));
    }
    if (categoryId != null) {
      query.where((t) => t.categoryId.equals(categoryId));
    }
    return _assemble(await query.get());
  }

  @override
  Future<bool> existsOccurrence(String occurrenceKey) async {
    final rows = await (_db.select(
      _db.transactions,
    )..where((t) => t.occurrenceKey.equals(occurrenceKey))).get();
    return rows.isNotEmpty;
  }

  @override
  Future<void> replace(TransactionRecord record) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.postings,
      )..where((p) => p.transactionId.equals(record.id))).go();
      await _db
          .into(_db.transactions)
          .insertOnConflictUpdate(_headerCompanion(record));
      for (final posting in record.postings) {
        await _db.into(_db.postings).insert(_postingCompanion(posting));
      }
    });
  }

  @override
  Future<void> delete(String id) async {
    // Проводки хранят внешний ключ на операцию, поэтому удаление должно быть
    // атомарным: сначала удаляем проводки, затем саму операцию.
    await _db.transaction(() async {
      await (_db.delete(
        _db.postings,
      )..where((p) => p.transactionId.equals(id))).go();
      await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<List<TransactionRecord>> _assemble(List<TransactionRow> rows) async {
    if (rows.isEmpty) {
      return const [];
    }
    final ids = rows.map((r) => r.id).toList();
    final postingRows = await (_db.select(
      _db.postings,
    )..where((p) => p.transactionId.isIn(ids))).get();
    final byTransaction = <String, List<Posting>>{};
    for (final posting in postingRows) {
      byTransaction
          .putIfAbsent(posting.transactionId, () => [])
          .add(_mapPosting(posting));
    }
    return rows
        .map(
          (row) => TransactionRecord(
            id: row.id,
            spaceId: row.spaceId,
            kind: row.kind,
            categoryId: row.categoryId,
            note: row.note,
            occurredAt: row.occurredAt,
            rateValue: row.rateValue == null
                ? null
                : BigInt.parse(row.rateValue!),
            rateScale: row.rateScale,
            sourceCurrencyCode: row.sourceCurrencyCode,
            recurringRuleId: row.recurringRuleId,
            occurrenceKey: row.occurrenceKey,
            createdAt: row.createdAt,
            updatedAt: row.updatedAt,
            postings: byTransaction[row.id] ?? const [],
          ),
        )
        .toList();
  }

  TransactionsCompanion _headerCompanion(TransactionRecord r) =>
      TransactionsCompanion.insert(
        id: r.id,
        spaceId: r.spaceId,
        kind: r.kind,
        categoryId: Value(r.categoryId),
        note: Value(r.note),
        occurredAt: r.occurredAt,
        rateValue: Value(r.rateValue?.toString()),
        rateScale: Value(r.rateScale),
        sourceCurrencyCode: Value(r.sourceCurrencyCode),
        recurringRuleId: Value(r.recurringRuleId),
        occurrenceKey: Value(r.occurrenceKey),
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  PostingsCompanion _postingCompanion(Posting p) => PostingsCompanion.insert(
    id: p.id,
    transactionId: p.transactionId,
    accountId: p.accountId,
    amountMinor: p.amountMinor,
    effect: p.effect,
    currencyCode: p.currencyCode,
    sourceAmountMinor: Value(p.sourceAmountMinor?.toString()),
    sourceCurrencyCode: Value(p.sourceCurrencyCode),
    createdAt: DateTime.now().toUtc(),
  );

  Posting _mapPosting(PostingRow row) => Posting(
    id: row.id,
    transactionId: row.transactionId,
    accountId: row.accountId,
    amountMinor: row.amountMinor,
    effect: row.effect,
    currencyCode: row.currencyCode,
    sourceAmountMinor: row.sourceAmountMinor == null
        ? null
        : BigInt.parse(row.sourceAmountMinor!),
    sourceCurrencyCode: row.sourceCurrencyCode,
  );
}
