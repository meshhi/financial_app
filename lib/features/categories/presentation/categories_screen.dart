import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../core/services/id_generator.dart';
import '../../../shared/localization/app_labels.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/ui/sheet_text_field.dart';
import '../../../shared/ui/user_feedback.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(l10n.categoriesTitle),
      ),
      floatingActionButton: FloatingAddButton(
        onPressed: () => _showAddSheet(context, ref),
      ),
      body: categories.when(
        loading: () => const AppConstrainedListView(
          children: [_CategorySkeleton(), _CategorySkeleton()],
        ),
        error: (error, stack) => AppConstrainedListView(
          children: [
            AppInlineError(
              message: l10n.categoriesLoadError,
              details: localizedError(error, l10n),
              onRetry: () => ref.invalidate(categoriesProvider),
            ),
          ],
        ),
        data: (items) => AppConstrainedListView(
          children: [
            if (items.isEmpty)
              AppEmptyState(
                icon: Icons.category_outlined,
                title: l10n.categoriesEmpty,
                message: l10n.homeYourMoneyInfo,
                actionLabel: l10n.commonAdd,
                onAction: () => _showAddSheet(context, ref),
              )
            else
              for (final item in items) ...[
                AppListRow(
                  icon: Icons.label_outline_rounded,
                  title: item.name,
                  subtitle: l10n.transactionKind(item.kind),
                  trailing: AppChip(
                    label: l10n.transactionKind(item.kind),
                    backgroundColor: item.kind == TransactionKind.income
                        ? context.appColors.incomeSoft
                        : context.appColors.expenseSoft,
                    color: item.kind == TransactionKind.income
                        ? context.appColors.incomeText
                        : context.appColors.expenseText,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _showAddSheet(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController();
    var kind = TransactionKind.expense;

    final result = await showAppBottomSheet<bool>(
      context,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) => AppBottomSheet(
          title: l10n.categoryNewTitle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetTextField(
                controller: nameController,
                label: l10n.commonName,
                autofocus: true,
              ),
              const SizedBox(height: AppSpacing.md),
              AppSegmentedControl<TransactionKind>(
                options: [
                  AppSegmentedOption(
                    value: TransactionKind.expense,
                    label: l10n.transactionKindExpense,
                  ),
                  AppSegmentedOption(
                    value: TransactionKind.income,
                    label: l10n.transactionKindIncome,
                  ),
                ],
                selected: kind,
                onChanged: (value) => setSheetState(() => kind = value),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: l10n.commonAdd,
                icon: Icons.add_rounded,
                expanded: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (result != true || !context.mounted) return;
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.categoryNameRequired)));
      return;
    }
    final spaceId = await activeSpaceIdOrError(context, ref, l10n);
    if (spaceId == null) return;

    final now = DateTime.now().toUtc();
    try {
      await ref
          .read(categoryRepositoryProvider)
          .upsert(
            Category(
              id: const IdGenerator().next(),
              spaceId: spaceId,
              name: name,
              kind: kind,
              createdAt: now,
              updatedAt: now,
            ),
          );
    } catch (error) {
      if (context.mounted) showLocalizedError(context, error, l10n);
    }
  }
}

class _CategorySkeleton extends StatelessWidget {
  const _CategorySkeleton();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: const [
          AppSkeleton(width: 40, height: 40, radius: AppRadii.small),
          SizedBox(width: AppSpacing.md),
          Expanded(child: AppSkeleton(height: 14)),
        ],
      ),
    );
  }
}
