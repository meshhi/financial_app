import 'package:drift/drift.dart';

import '../domain/account_role.dart';
import '../domain/posting_effect.dart';
import '../domain/recurring.dart';
import '../domain/space.dart';
import '../domain/transaction_kind.dart';

/// Хранит BigInt как десятичную строку, чтобы избежать переполнения SQLite INTEGER.
class BigIntConverter extends TypeConverter<BigInt, String> {
  const BigIntConverter();

  @override
  BigInt fromSql(String value) => BigInt.parse(value);

  @override
  String toSql(BigInt value) => value.toString();
}

class AccountTypeConverter extends TypeConverter<AccountType, String> {
  const AccountTypeConverter();

  @override
  AccountType fromSql(String value) => AccountType.values.byName(value);

  @override
  String toSql(AccountType value) => value.name;
}

class TransactionKindConverter extends TypeConverter<TransactionKind, String> {
  const TransactionKindConverter();

  @override
  TransactionKind fromSql(String value) => TransactionKind.values.byName(value);

  @override
  String toSql(TransactionKind value) => value.name;
}

class PostingEffectConverter extends TypeConverter<PostingEffect, int> {
  const PostingEffectConverter();

  @override
  PostingEffect fromSql(int value) =>
      value == 1 ? PostingEffect.increase : PostingEffect.decrease;

  @override
  int toSql(PostingEffect value) => value.value;
}

class SpaceKindConverter extends TypeConverter<SpaceKind, String> {
  const SpaceKindConverter();

  @override
  SpaceKind fromSql(String value) => SpaceKind.values.byName(value);

  @override
  String toSql(SpaceKind value) => value.name;
}

class RecurringUnitConverter
    extends TypeConverter<RecurringIntervalUnit, String> {
  const RecurringUnitConverter();

  @override
  RecurringIntervalUnit fromSql(String value) =>
      RecurringIntervalUnit.values.byName(value);

  @override
  String toSql(RecurringIntervalUnit value) => value.name;
}
