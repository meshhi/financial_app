import '../../../core/domain/exchange_rate.dart';
import '../../../core/domain/money.dart';
import '../../../core/domain/recurring.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../core/services/clock.dart';
import '../../transactions/domain/transaction_draft.dart';
import '../../transactions/domain/transaction_repository.dart';
import '../../transactions/domain/transaction_service.dart';
import 'recurring_repository.dart';
import 'recurring_rule.dart';

class RecurringService {
  const RecurringService({
    required this.rules,
    required this.transactions,
    required this.transactionService,
    required this.clock,
  });

  final RecurringRepository rules;
  final TransactionRepository transactions;
  final TransactionService transactionService;
  final Clock clock;

  /// Создает просроченные операции и возвращает количество новых записей.
  Future<int> materializeDue() async {
    final now = clock().toUtc();
    final dueRules = await rules.due(now);
    var created = 0;

    for (final rule in dueRules) {
      // Некорректное правило не должно блокировать остальные: ошибка одного
      // правила не меняет nextRunAt, поэтому его можно будет повторить позже.
      try {
        final occurrenceKey = '${rule.id}:${_dateKey(rule.nextRunAt)}';
        if (await transactions.existsOccurrence(occurrenceKey)) {
          await rules.upsert(
            rule.copyWith(nextRunAt: _advance(rule), updatedAt: now),
          );
          continue;
        }

        ExactRate? rate;
        if (rule.rateValue != null && rule.rateScale != null) {
          rate = ExactRate(
            fromCode: rule.currencyCode,
            toCode: rule.targetCurrencyCode,
            value: rule.rateValue!,
            scale: rule.rateScale!,
          );
        }

        final isTransfer = rule.kind == TransactionKind.transfer;
        if (isTransfer && rule.sourceAccountId == null) {
          throw ArgumentError('У правила перевода не указан счет источник');
        }
        final sourceAmount = Money(rule.amountMinor, rule.currencyCode);
        final draft = TransactionDraft(
          kind: rule.kind,
          spaceId: rule.spaceId,
          sourceAccountId: isTransfer
              ? rule.sourceAccountId!
              : rule.targetAccountId,
          targetAccountId: isTransfer ? rule.targetAccountId : null,
          sourceAmount: sourceAmount,
          targetAmount: isTransfer
              ? (rate == null ? sourceAmount : rate.convert(sourceAmount))
              : null,
          categoryId: rule.categoryId,
          note: 'Регулярная операция',
          occurredAt: rule.nextRunAt,
          rate: rate,
          recurringRuleId: rule.id,
          occurrenceKey: occurrenceKey,
        );

        await transactionService.record(draft, kind: rule.kind);
        created++;
        await rules.upsert(
          rule.copyWith(nextRunAt: _advance(rule), updatedAt: now),
        );
      } catch (_) {
        continue;
      }
    }
    return created;
  }

  DateTime _advance(RecurringRule rule) {
    switch (rule.intervalUnit) {
      case RecurringIntervalUnit.day:
        return rule.nextRunAt.add(Duration(days: rule.intervalCount));
      case RecurringIntervalUnit.month:
        return DateTime(
          rule.nextRunAt.year,
          rule.nextRunAt.month + rule.intervalCount,
          rule.nextRunAt.day,
          rule.nextRunAt.hour,
          rule.nextRunAt.minute,
        ).toUtc();
    }
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
