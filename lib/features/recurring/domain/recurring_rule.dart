import '../../../core/domain/recurring.dart';
import '../../../core/domain/transaction_kind.dart';

class RecurringRule {
  final String id;
  final String spaceId;
  final TransactionKind kind;
  final String? sourceAccountId;
  final String targetAccountId;
  final String? categoryId;
  final BigInt amountMinor;
  final String currencyCode;
  final String targetCurrencyCode;
  final BigInt? rateValue;
  final int? rateScale;
  final int intervalCount;
  final RecurringIntervalUnit intervalUnit;
  final DateTime nextRunAt;
  final DateTime? endAt;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RecurringRule({
    required this.id,
    required this.spaceId,
    required this.kind,
    this.sourceAccountId,
    required this.targetAccountId,
    this.categoryId,
    required this.amountMinor,
    required this.currencyCode,
    required this.targetCurrencyCode,
    this.rateValue,
    this.rateScale,
    required this.intervalCount,
    required this.intervalUnit,
    required this.nextRunAt,
    this.endAt,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  RecurringRule copyWith({
    DateTime? nextRunAt,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return RecurringRule(
      id: id,
      spaceId: spaceId,
      kind: kind,
      sourceAccountId: sourceAccountId,
      targetAccountId: targetAccountId,
      categoryId: categoryId,
      amountMinor: amountMinor,
      currencyCode: currencyCode,
      targetCurrencyCode: targetCurrencyCode,
      rateValue: rateValue,
      rateScale: rateScale,
      intervalCount: intervalCount,
      intervalUnit: intervalUnit,
      nextRunAt: nextRunAt ?? this.nextRunAt,
      endAt: endAt,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
