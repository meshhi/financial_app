import '../../../core/domain/transaction_kind.dart';
import '../../transactions/domain/transaction_record.dart';

/// Подготовленная для отображения операция Home.
///
/// Не является альтернативной финансовой моделью: хранит ссылку на исходную
/// [TransactionRecord] и вычисленные подписи.
class HomeTransactionItem {
  const HomeTransactionItem({
    required this.record,
    required this.title,
    required this.subtitle,
    required this.amountMinor,
    required this.currencyCode,
    required this.decimalDigits,
    required this.occurredAt,
    required this.kind,
  });

  final TransactionRecord record;
  final String title;
  final String? subtitle;
  final BigInt amountMinor;
  final String currencyCode;
  final int decimalDigits;
  final DateTime occurredAt;
  final TransactionKind kind;
}
