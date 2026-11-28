import 'account.dart';

abstract class AccountRepository {
  Stream<List<Account>> watchAll({String? spaceId});

  Future<List<Account>> getAll();

  Future<Account?> findById(String id);

  Future<void> upsert(Account account);

  Future<void> archive(String id);

  Stream<List<AccountBalance>> watchWithBalances({String? spaceId});
}
