import '../../../core/domain/transaction_kind.dart';

class Category {
  final String id;
  final String spaceId;
  final String name;
  final TransactionKind kind;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Category({
    required this.id,
    required this.spaceId,
    required this.name,
    required this.kind,
    required this.createdAt,
    required this.updatedAt,
  });
}
