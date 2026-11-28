import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/domain/account_role.dart';
import '../../../core/services/id_generator.dart';
import '../../../shared/formatters/money_formatter.dart';

class AccountEditorScreen extends ConsumerStatefulWidget {
  const AccountEditorScreen({super.key, this.accountId});

  final String? accountId;

  @override
  ConsumerState<AccountEditorScreen> createState() =>
      _AccountEditorScreenState();
}

class _AccountEditorScreenState extends ConsumerState<AccountEditorScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController(text: '0');
  final _noteController = TextEditingController();
  AccountType _type = AccountType.bank;
  String _currency = 'RUB';
  bool _initialized = false;
  String? _spaceId;
  DateTime? _createdAt;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final id = widget.accountId;
    if (id == null) return;
    final account = await ref.read(accountByIdProvider(id).future);
    if (account == null || !mounted) return;
    setState(() {
      _nameController.text = account.name;
      _amountController.text = _minorToString(
        account.initialBalanceMinor,
        digitsFor(ref.read(currenciesProvider), account.currencyCode),
      );
      _noteController.text = account.note ?? '';
      _type = account.type;
      _currency = account.currencyCode;
      _spaceId = account.spaceId;
      _createdAt = account.createdAt;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencies = ref.watch(currenciesProvider);
    final settings = ref.watch(settingsProvider);

    if (!_initialized) {
      _initialized = true;
      _currency = settings.value?.defaultCurrency ?? 'RUB';
      _spaceId = settings.value?.activeSpaceId ?? '';
      _loadExisting();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.accountId == null ? 'Новый счет' : 'Редактирование счета',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Название',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<AccountType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Тип счета',
                border: OutlineInputBorder(),
              ),
              items: AccountType.values
                  .map(
                    (type) =>
                        DropdownMenuItem(value: type, child: Text(type.label)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _type = value ?? _type),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _currency,
              decoration: const InputDecoration(
                labelText: 'Валюта',
                border: OutlineInputBorder(),
              ),
              items: (currencies.value ?? const [])
                  .map(
                    (currency) => DropdownMenuItem(
                      value: currency.code,
                      child: Text(currency.code),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _currency = value ?? _currency),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _type.role == AccountRole.liability
                    ? 'Сумма долга'
                    : 'Начальный остаток',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Примечание',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Сохранить')),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Введите название счета')));
      return;
    }
    final digits = digitsFor(ref.read(currenciesProvider), _currency);
    final initial = parseAmount(_amountController.text, digits);
    final now = DateTime.now().toUtc();
    final account = Account(
      id: widget.accountId ?? const IdGenerator().next(),
      spaceId: _spaceId ?? settingsSpaceId(),
      name: name,
      type: _type,
      currencyCode: _currency,
      initialBalanceMinor: initial,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      createdAt: _createdAt ?? now,
      updatedAt: now,
    );
    await ref.read(accountRepositoryProvider).upsert(account);
    if (mounted) context.go('/accounts');
  }

  String settingsSpaceId() {
    final spaceId = ref.read(settingsProvider).value?.activeSpaceId;
    if (spaceId == null || spaceId.isEmpty) {
      throw StateError('Финансовое пространство не создано');
    }
    return spaceId;
  }

  String _minorToString(BigInt minor, int digits) {
    if (digits == 0) return minor.toString();
    final negative = minor.isNegative;
    final raw = minor.abs().toString().padLeft(digits + 1, '0');
    return '${negative ? '-' : ''}${raw.substring(0, raw.length - digits)}.${raw.substring(raw.length - digits)}';
  }
}
