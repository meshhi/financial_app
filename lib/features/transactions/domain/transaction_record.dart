import '../../../core/domain/posting.dart';
import '../../../core/domain/transaction_kind.dart';

class TransactionRecord {
  final String id;
  final String spaceId;
  final TransactionKind kind;
  final String? categoryId;
  final String? note;
  final DateTime occurredAt;
  final BigInt? rateValue;
  final int? rateScale;
  final String? sourceCurrencyCode;
  final String? recurringRuleId;
  final String? occurrenceKey;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Posting> postings;

  const TransactionRecord({
    required this.id,
    required this.spaceId,
    required this.kind,
    this.categoryId,
    this.note,
    required this.occurredAt,
    this.rateValue,
    this.rateScale,
    this.sourceCurrencyCode,
    this.recurringRuleId,
    this.occurrenceKey,
    required this.createdAt,
    required this.updatedAt,
    required this.postings,
  });
}
