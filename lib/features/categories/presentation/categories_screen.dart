import 'package:finance_app/features/categories/categories.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/services/id_generator.dart';
import '../../../core/domain/transaction_kind.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Категории')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Ошибка: $error')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Категорий пока нет'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) => ListTile(
              title: Text(items[index].name),
              trailing: Text(items[index].kind.label),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    var kind = TransactionKind.expense;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новая категория'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Название'),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            DropdownButton<TransactionKind>(
              value: kind,
              items: const [
                DropdownMenuItem(
                  value: TransactionKind.expense,
                  child: Text('Расход'),
                ),
                DropdownMenuItem(
                  value: TransactionKind.income,
                  child: Text('Доход'),
                ),
              ],
              onChanged: (value) => kind = value ?? kind,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Добавить'),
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
