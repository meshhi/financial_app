import 'dart:async';

import 'package:intl/date_symbol_data_local.dart';

/// Инициализирует данные локалей `intl` для всех тестовых файлов.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await initializeDateFormatting();
  await testMain();
}
