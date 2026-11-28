import '../../../core/domain/exchange_rate.dart';
import '../../../core/domain/money.dart';
import '../../../core/domain/transaction_kind.dart';

class TransactionDraft {
  final TransactionKind kind;
  final String spaceId;
  final String sourceAccountId;
  final String? targetAccountId;
  final Money sourceAmount;
  final Money? targetAmount;
  final String? categoryId;
  final String? note;
  final DateTime occurredAt;
  final ExactRate? rate;
  final String? recurringRuleId;
  final String? occurrenceKey;

  const TransactionDraft({
    required this.kind,
    required this.spaceId,
    required this.sourceAccountId,
    this.targetAccountId,
    required this.sourceAmount,
    this.targetAmount,
    this.categoryId,
    this.note,
    required this.occurredAt,
    this.rate,
    this.recurringRuleId,
    this.occurrenceKey,
  });
}
