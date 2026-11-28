import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/domain/exchange_rate.dart';
import '../../../core/domain/money.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../domain/transaction_draft.dart';

class TransactionEditorScreen extends ConsumerStatefulWidget {
  const TransactionEditorScreen({
    super.key,
    this.transactionId,
    this.kind = TransactionKind.expense,
  });

  final String? transactionId;
  final TransactionKind kind;

  @override
  ConsumerState<TransactionEditorScreen> createState() =>
      _TransactionEditorScreenState();
}

class _TransactionEditorScreenState
    extends ConsumerState<TransactionEditorScreen> {
  final _amountController = TextEditingController(text: '0');
  final _targetAmountController = TextEditingController(text: '0');
  final _noteController = TextEditingController();

  late TransactionKind _kind;
  String? _sourceAccountId;
  String? _targetAccountId;
  String _sourceCurrency = 'RUB';
  String _targetCurrency = 'RUB';
  String? _categoryId;
  DateTime _occurredAt = DateTime.now();
  String? _spaceId;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _kind = widget.kind;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _targetAmountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final id = widget.transactionId;
    if (id == null) return;
    final record = await ref.read(transactionRepositoryProvider).findById(id);
    if (record == null || !mounted) return;
    final sourcePosting = record.postings.firstOrNull;
    final targetPosting = record.postings.length > 1
        ? record.postings[1]
        : null;
    setState(() {
      _kind = record.kind;
      _sourceAccountId = sourcePosting?.accountId;
      _targetAccountId = targetPosting?.accountId;
      _sourceCurrency = sourcePosting?.currencyCode ?? 'RUB';
      _targetCurrency = targetPosting?.currencyCode ?? 'RUB';
      _categoryId = record.categoryId;
      _occurredAt = record.occurredAt;
      _noteController.text = record.note ?? '';
      _spaceId = record.spaceId;
      if (sourcePosting != null) {
        _amountController.text = _minorToString(
          sourcePosting.amountMinor,
          _sourceCurrency,
        );
      }
      if (targetPosting != null) {
        _targetAmountController.text = _minorToString(
          targetPosting.amountMinor,
          _targetCurrency,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountBalancesProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final settings = ref.watch(settingsProvider);

    if (!_initialized) {
      _initialized = true;
      _spaceId = settings.value?.activeSpaceId;
      if (accounts.isNotEmpty) {
        _sourceAccountId ??= accounts.first.account.id;
        _sourceCurrency = accounts.first.account.currencyCode;
      }
      if (accounts.length > 1) {
        _targetAccountId ??= accounts[1].account.id;
        _targetCurrency = accounts[1].account.currencyCode;
      }
      _loadExisting();
    }

    final relevantCategories = categories
        .where((c) => c.kind == _kind)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transactionId == null
              ? 'Новая операция'
              : 'Редактирование операции',
        ),
        actions: [
          if (widget.transactionId != null)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Удалить',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<TransactionKind>(
              initialValue: _kind,
              decoration: const InputDecoration(
                labelText: 'Тип операции',
                border: OutlineInputBorder(),
              ),
              items: TransactionKind.values
                  .map(
                    (kind) =>
                        DropdownMenuItem(value: kind, child: Text(kind.label)),
                  )
                  .toList(),
              onChanged: (value) => setState(() {
                _kind = value ?? _kind;
                _categoryId = null;
              }),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _sourceAccountId,
              decoration: const InputDecoration(
                labelText: 'Счет',
                border: OutlineInputBorder(),
              ),
              items: accounts
                  .map(
                    (item) => DropdownMenuItem(
                      value: item.account.id,
                      child: Text(item.account.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() {
                _sourceAccountId = value;
                final account = accounts
                    .where((a) => a.account.id == value)
                    .firstOrNull;
                _sourceCurrency =
                    account?.account.currencyCode ?? _sourceCurrency;
              }),
            ),
            const SizedBox(height: 16),
            if (_kind == TransactionKind.transfer) ...[
              DropdownButtonFormField<String>(
                initialValue: _targetAccountId,
                decoration: const InputDecoration(
                  labelText: 'Счет получателя',
                  border: OutlineInputBorder(),
                ),
                items: accounts
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.account.id,
                        child: Text(item.account.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() {
                  _targetAccountId = value;
                  final account = accounts
                      .where((a) => a.account.id == value)
                      .firstOrNull;
                  _targetCurrency =
                      account?.account.currencyCode ?? _targetCurrency;
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _targetAmountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Сумма получателя, $_targetCurrency',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Сумма, $_sourceCurrency',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (_kind != TransactionKind.transfer) ...[
              DropdownButtonFormField<String?>(
                initialValue: _categoryId,
                decoration: const InputDecoration(
                  labelText: 'Категория',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Без категории'),
                  ),
                  ...relevantCategories.map(
                    (category) => DropdownMenuItem<String?>(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _categoryId = value),
              ),
              const SizedBox(height: 16),
            ],
            OutlinedButton(
              onPressed: _pickDate,
              child: Text(
                'Дата: ${_occurredAt.toIso8601String().substring(0, 10)}',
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _occurredAt = picked);
    }
  }

  Future<void> _save() async {
    final currencies = ref.read(currenciesProvider);
    final sourceDigits = digitsFor(currencies, _sourceCurrency);
    final targetDigits = digitsFor(currencies, _targetCurrency);
    final sourceMinor = parseAmount(_amountController.text, sourceDigits);

    if (_sourceAccountId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Выберите счет')));
      return;
    }
    if (_kind == TransactionKind.transfer && _targetAccountId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Выберите счет получателя')));
      return;
    }

    Money? targetAmount;
    ExactRate? rate;
    if (_kind == TransactionKind.transfer) {
      final targetMinor = parseAmount(
        _targetAmountController.text,
        targetDigits,
      );
      targetAmount = Money(targetMinor, _targetCurrency);
      if (_sourceCurrency != _targetCurrency && sourceMinor > BigInt.zero) {
        rate = ExactRate(
          fromCode: _sourceCurrency,
          toCode: _targetCurrency,
          value: targetMinor * BigInt.from(10).pow(9) ~/ sourceMinor,
          scale: 9,
        );
      }
    }

    final draft = TransactionDraft(
      kind: _kind,
      spaceId: _spaceId ?? settingsSpaceId(),
      sourceAccountId: _sourceAccountId!,
      targetAccountId: _kind == TransactionKind.transfer
          ? _targetAccountId
          : null,
      sourceAmount: Money(sourceMinor, _sourceCurrency),
      targetAmount: targetAmount,
      categoryId: _kind == TransactionKind.transfer ? null : _categoryId,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      occurredAt: _occurredAt,
      rate: rate,
    );

    final service = ref.read(transactionServiceProvider);
    if (widget.transactionId == null) {
      await service.record(draft, kind: _kind);
    } else {
      await service.edit(widget.transactionId!, draft);
    }
    if (mounted) context.go('/transactions');
  }

  Future<void> _delete() async {
    final id = widget.transactionId;
    if (id == null) return;
    await ref.read(transactionServiceProvider).delete(id);
    if (mounted) context.go('/transactions');
  }

  String settingsSpaceId() {
    final spaceId = ref.read(settingsProvider).value?.activeSpaceId;
    if (spaceId == null || spaceId.isEmpty) {
      throw StateError('Финансовое пространство не создано');
    }
    return spaceId;
  }

  String _minorToString(BigInt minor, String code) {
    final digits = digitsFor(ref.read(currenciesProvider), code);
    return formatMinor(
      minor,
      code,
      digits,
    ).replaceAll(' $code', '').replaceAll(' ', '');
  }
}
