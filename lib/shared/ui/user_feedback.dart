import 'package:finance_app/app/di.dart';
import 'package:finance_app/core/domain/finance_failure.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/error_labels.dart';

/// Возвращает активное пространство или показывает локализованную ошибку.
///
/// Используется в редакторах перед записью: отсутствие пространства не должно
/// приводить к исключению и сохранению сущности с пустым `spaceId`.
Future<String?> activeSpaceIdOrError(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final settings = await ref.read(settingsProvider.future);
  final spaceId = settings.activeSpaceId;
  if (spaceId == null || spaceId.isEmpty) {
    if (context.mounted) {
      showLocalizedError(context, const FinancialSpaceMissingFailure(), l10n);
    }
    return null;
  }
  return spaceId;
}

/// Показывает уже локализованное сообщение об ошибке записи.
void showLocalizedError(
  BuildContext context,
  Object error,
  AppLocalizations l10n,
) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(localizedError(error, l10n))));
}
