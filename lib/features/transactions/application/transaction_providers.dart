import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di.dart';
import '../domain/transaction_record.dart';

final transactionsProvider = StreamProvider<List<TransactionRecord>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchAll();
});
