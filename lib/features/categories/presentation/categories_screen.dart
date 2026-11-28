import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/services/id_generator.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../shared/localization/app_labels.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text(localizedError(error, l10n))),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.categoriesEmpty));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) => ListTile(
              title: Text(items[index].name),
              trailing: Text(l10n.transactionKind(items[index].kind)),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController();
    var kind = TransactionKind.expense;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.categoryNewTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: l10n.commonName),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            DropdownButton<TransactionKind>(
              value: kind,
              items: [
                DropdownMenuItem(
                  value: TransactionKind.expense,
                  child: Text(l10n.transactionKindExpense),
                ),
                DropdownMenuItem(
                  value: TransactionKind.income,
                  child: Text(l10n.transactionKindIncome),
                ),
              ],
              onChanged: (value) => kind = value ?? kind,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonAdd),
          ),
        ],
      ),
    );
    if (result != true || !context.mounted) return;
    final name = nameController.text.trim();
    if (name.isEmpty) return;
    final now = DateTime.now().toUtc();
    final spaceId = ref.read(settingsProvider).value?.activeSpaceId ?? '';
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
  }
}
