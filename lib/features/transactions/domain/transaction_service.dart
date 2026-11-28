import '../../../core/domain/exchange_rate.dart';
import '../../../core/domain/finance_failure.dart';
import '../../../core/domain/money.dart';
import '../../../core/domain/posting.dart';
import '../../../core/domain/posting_effect.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/id_generator.dart';
import '../../../core/services/ledger.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/domain/account_repository.dart';
import 'transaction_draft.dart';
import 'transaction_record.dart';
import 'transaction_repository.dart';

class TransactionService {
  const TransactionService({
    required this.accounts,
    required this.transactions,
    required this.ids,
    required this.clock,
    required this.ledger,
  });

  final AccountRepository accounts;
  final TransactionRepository transactions;
  final IdGenerator ids;
  final Clock clock;
  final Ledger ledger;

  Future<void> record(
    TransactionDraft draft, {
    required TransactionKind kind,
  }) async {
    switch (kind) {
      case TransactionKind.income:
        await recordIncome(draft);
      case TransactionKind.expense:
        await recordExpense(draft);
      case TransactionKind.transfer:
        await transfer(draft);
    }
  }

  Future<void> recordIncome(TransactionDraft draft) => _save(draft);

  Future<void> recordExpense(TransactionDraft draft) => _save(draft);

  Future<void> transfer(TransactionDraft draft) => _save(draft);

  Future<void> edit(String id, TransactionDraft draft) async {
    final existing = await transactions.findById(id);
    if (existing == null) {
      throw NotFoundFailure('Операция не найдена');
    }
    await _save(draft, id: id, createdAt: existing.createdAt);
  }

  Future<void> delete(String id) => transactions.delete(id);

  Future<void> _save(
    TransactionDraft draft, {
    String? id,
    DateTime? createdAt,
  }) async {
    final record = await _buildRecord(draft, id: id, createdAt: createdAt);
    ledger.validate(record.kind, record.postings);
    await transactions.replace(record);
  }

  Future<TransactionRecord> _buildRecord(
    TransactionDraft draft, {
    String? id,
    DateTime? createdAt,
  }) async {
    final now = clock().toUtc();
    final transactionId = id ?? ids.next();
    final source = await _requireAccount(draft.sourceAccountId);
    final sourceAmountMinor = await _amountForAccount(
      draft.sourceAmount,
      source,
      draft.rate,
    );

    switch (draft.kind) {
      case TransactionKind.income:
      case TransactionKind.expense:
        final effect = draft.kind == TransactionKind.income
            ? PostingEffect.increase
            : PostingEffect.decrease;
        final isConverted =
            draft.sourceAmount.currencyCode != source.currencyCode;
        return TransactionRecord(
          id: transactionId,
          spaceId: draft.spaceId,
          kind: draft.kind,
          categoryId: draft.categoryId,
          note: draft.note,
          occurredAt: draft.occurredAt.toUtc(),
          rateValue: isConverted ? draft.rate?.value : null,
          rateScale: isConverted ? draft.rate?.scale : null,
          sourceCurrencyCode: isConverted
              ? draft.sourceAmount.currencyCode
              : null,
          recurringRuleId: draft.recurringRuleId,
          occurrenceKey: draft.occurrenceKey,
          createdAt: createdAt ?? now,
          updatedAt: now,
          postings: [
            Posting(
              id: ids.next(),
              transactionId: transactionId,
              accountId: source.id,
              amountMinor: sourceAmountMinor,
              effect: effect,
              currencyCode: source.currencyCode,
              sourceAmountMinor: isConverted
                  ? draft.sourceAmount.minorAmount
                  : null,
              sourceCurrencyCode: isConverted
                  ? draft.sourceAmount.currencyCode
                  : null,
            ),
          ],
        );

      case TransactionKind.transfer:
        final targetId = draft.targetAccountId;
        if (targetId == null) {
          throw const ValidationFailure(
            'Для перевода не выбран счет получателя',
          );
        }
        if (targetId == source.id) {
          throw const ValidationFailure(
            'Перевод между одним и тем же счетом запрещен',
          );
        }
        final target = await _requireAccount(targetId);
        final targetAmount = draft.targetAmount;
        if (targetAmount == null) {
          throw const ValidationFailure('Не указана сумма на счете получателя');
        }
        if (targetAmount.currencyCode != target.currencyCode) {
          throw const CurrencyMismatchFailure(
            'Валюта получателя не совпадает с валютой счета',
          );
        }
        final sameCurrency = source.currencyCode == target.currencyCode;
        return TransactionRecord(
          id: transactionId,
          spaceId: draft.spaceId,
          kind: TransactionKind.transfer,
          note: draft.note,
          occurredAt: draft.occurredAt.toUtc(),
          rateValue: sameCurrency ? null : draft.rate?.value,
          rateScale: sameCurrency ? null : draft.rate?.scale,
          sourceCurrencyCode: sameCurrency ? null : source.currencyCode,
          recurringRuleId: draft.recurringRuleId,
          occurrenceKey: draft.occurrenceKey,
          createdAt: createdAt ?? now,
          updatedAt: now,
          postings: [
            Posting(
              id: ids.next(),
              transactionId: transactionId,
              accountId: source.id,
              amountMinor: sourceAmountMinor,
              effect: PostingEffect.decrease,
              currencyCode: source.currencyCode,
              sourceAmountMinor: draft.sourceAmount.minorAmount,
              sourceCurrencyCode: draft.sourceAmount.currencyCode,
            ),
            Posting(
              id: ids.next(),
              transactionId: transactionId,
              accountId: target.id,
              amountMinor: targetAmount.minorAmount,
              effect: PostingEffect.increase,
              currencyCode: target.currencyCode,
            ),
          ],
        );
    }
  }

  Future<Account> _requireAccount(String id) async {
    final account = await accounts.findById(id);
    if (account == null) {
      throw NotFoundFailure('Счет не найден: $id');
    }
    return account;
  }

  Future<BigInt> _amountForAccount(
    Money amount,
    Account account,
    ExactRate? rate,
  ) async {
    if (amount.currencyCode == account.currencyCode) {
      return amount.minorAmount;
    }
    if (rate == null) {
      throw const CurrencyMismatchFailure(
        'Для конвертации необходимо указать курс',
      );
    }
    if (rate.fromCode != amount.currencyCode ||
        rate.toCode != account.currencyCode) {
      throw const CurrencyMismatchFailure(
        'Курс не соответствует валютам операции',
      );
    }
    return rate.convertMinor(amount.minorAmount);
  }
}
