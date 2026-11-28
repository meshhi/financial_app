import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di.dart';
import '../domain/account.dart';

final accountBalancesProvider = StreamProvider<List<AccountBalance>>((ref) {
  return ref.watch(accountRepositoryProvider).watchWithBalances();
});

final accountByIdProvider = FutureProvider.family<Account?, String>((
  ref,
  id,
) async {
  return ref.watch(accountRepositoryProvider).findById(id);
});
