import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/core/services/id_generator.dart';
import 'package:finance_app/core/services/ledger.dart';
import 'package:finance_app/features/recurring/domain/recurring_service.dart';
import 'package:finance_app/features/transactions/domain/transaction_draft.dart';
import 'package:finance_app/features/transactions/domain/transaction_repository.dart';
import 'package:finance_app/features/transactions/domain/transaction_service.dart';

import 'fake_repositories.dart';

/// Сервис операций, который запоминает черновик вместо записи в БД.
class FakeTransactionService extends TransactionService {
  FakeTransactionService({required this.repository})
    : super(
        accounts: FakeAccountRepository(const []),
        transactions: repository,
        ids: const IdGenerator(),
        clock: () => DateTime.utc(2026, 11, 28, 12),
        ledger: const Ledger(),
      );

  final TransactionRepository repository;

  TransactionDraft? lastDraft;
  TransactionKind? lastKind;
  String? editedId;
  String? deletedId;
  Object? error;

  @override
  Future<void> record(
    TransactionDraft draft, {
    required TransactionKind kind,
  }) async {
    if (error != null) throw error!;
    lastDraft = draft;
    lastKind = kind;
  }

  @override
  Future<void> edit(String id, TransactionDraft draft) async {
    if (error != null) throw error!;
    editedId = id;
    lastDraft = draft;
  }

  @override
  Future<void> delete(String id) async {
    if (error != null) throw error!;
    deletedId = id;
  }
}

/// Сервис регулярных операций с управляемой ошибкой материализации.
class FakeRecurringService extends RecurringService {
  FakeRecurringService({this.created = 0, this.error})
    : super(
        rules: FakeRecurringRepository(const []),
        transactions: FakeTransactionRepository(const []),
        transactionService: FakeTransactionService(
          repository: FakeTransactionRepository(const []),
        ),
        clock: () => DateTime.utc(2026, 11, 28, 12),
      );

  int created;
  final Object? error;
  int callCount = 0;

  @override
  Future<int> materializeDue() async {
    callCount++;
    if (error != null) throw error!;
    return created;
  }
}
