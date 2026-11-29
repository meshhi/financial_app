import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/navigation/back_navigation.dart';
import '../../../core/domain/exchange_rate.dart';
import '../../../core/domain/money.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/app_labels.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/ui/user_feedback.dart';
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
  String? _sourceAccountCurrency;
  String? _targetAccountCurrency;
  ExactRate? _savedRate;
  String? _originalSourceText;
  String? _originalTargetText;
  String? _originalSourceAccountId;
  String? _originalTargetAccountId;
  TransactionKind? _originalKind;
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
    // Историческая валюта и курс хранятся в записи операции, а не выводятся
    // из валюты счета: иначе повторное сохранение меняет сумму операции.
    final sourceCurrency =
        record.sourceCurrencyCode ?? sourcePosting?.currencyCode ?? 'RUB';
    final sourceMinor =
        sourcePosting?.sourceAmountMinor ?? sourcePosting?.amountMinor;
    final targetCurrency = targetPosting?.currencyCode ?? sourceCurrency;
    final accountCurrency = sourcePosting?.currencyCode ?? sourceCurrency;
    ExactRate? savedRate;
    if (record.rateValue != null &&
        record.rateScale != null &&
        sourcePosting != null) {
      savedRate = ExactRate(
        fromCode: sourceCurrency,
        toCode: record.kind == TransactionKind.transfer
            ? targetCurrency
            : accountCurrency,
        value: record.rateValue!,
        scale: record.rateScale!,
      );
    }
    setState(() {
      _kind = record.kind;
      _sourceAccountId = sourcePosting?.accountId;
      _targetAccountId = targetPosting?.accountId;
      _sourceCurrency = sourceCurrency;
      _targetCurrency = targetCurrency;
      _sourceAccountCurrency = accountCurrency;
      _targetAccountCurrency = targetPosting != null ? targetCurrency : null;
      _savedRate = savedRate;
      _categoryId = record.categoryId;
      _occurredAt = record.occurredAt;
      _noteController.text = record.note ?? '';
      _spaceId = record.spaceId;
      if (sourceMinor != null) {
        _amountController.text = _minorToString(sourceMinor, sourceCurrency);
      }
      if (targetPosting != null) {
        _targetAmountController.text = _minorToString(
          targetPosting.amountMinor,
          targetCurrency,
        );
      }
      _originalSourceText = _amountController.text;
      _originalTargetText = _targetAmountController.text;
      _originalSourceAccountId = _sourceAccountId;
      _originalTargetAccountId = _targetAccountId;
      _originalKind = record.kind;
    });
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountBalancesProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final settings = ref.watch(settingsProvider);
    final accounts = accountsAsync.value ?? const [];
    final categories = categoriesAsync.value ?? const [];
    final l10n = AppLocalizations.of(context);

    // Инициализация должна ждать загрузки счетов и настроек: иначе редактор
    // запоминает пустой список счетов и сохраняет операцию без счёта.
    if (!_initialized && accountsAsync.hasValue && settings.hasValue) {
      _initialized = true;
      _spaceId = settings.value?.activeSpaceId;
      if (widget.transactionId == null) {
        if (accounts.isNotEmpty) {
          _sourceAccountId ??= accounts.first.account.id;
          _sourceCurrency = accounts.first.account.currencyCode;
        }
        if (accounts.length > 1) {
          _targetAccountId ??= accounts[1].account.id;
          _targetCurrency = accounts[1].account.currencyCode;
        }
      }
      if (accounts.isNotEmpty) {
        _sourceAccountCurrency ??= accounts.first.account.currencyCode;
      }
      if (accounts.length > 1) {
        _targetAccountCurrency ??= accounts[1].account.currencyCode;
      }
      _loadExisting();
    }

    final relevantCategories = categories
        .where((c) => c.kind == _kind)
        .toList();

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(
          widget.transactionId == null
              ? l10n.transactionNewTitle
              : l10n.transactionEditTitle,
        ),
        actions: [
          if (widget.transactionId != null)
            AppIconButton(
              onPressed: _delete,
              icon: Icons.delete_outline_rounded,
              tooltip: l10n.commonDelete,
            ),
        ],
      ),
      body: AppConstrainedListView(
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<TransactionKind>(
                  isExpanded: true,
                  initialValue: _kind,
                  decoration: _fieldDecoration(l10n.transactionKindLabel),
                  items: TransactionKind.values
                      .map(
                        (kind) => DropdownMenuItem(
                          value: kind,
                          child: Text(l10n.transactionKind(kind)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() {
                    _kind = value ?? _kind;
                    _categoryId = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _sourceAccountId,
                  decoration: _fieldDecoration(l10n.accountLabel),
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
                    _sourceAccountCurrency =
                        account?.account.currencyCode ?? _sourceAccountCurrency;
                  }),
                ),
                if (_kind == TransactionKind.transfer) ...[
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _targetAccountId,
                    decoration: _fieldDecoration(l10n.accountTargetLabel),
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
                      _targetAccountCurrency =
                          account?.account.currencyCode ??
                          _targetAccountCurrency;
                    }),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _targetAmountController,
                    keyboardType: TextInputType.number,
                    decoration: _fieldDecoration(
                      l10n.transactionTargetAmountLabel(_targetCurrency),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: _fieldDecoration(
                    l10n.transactionAmountLabel(_sourceCurrency),
                  ),
                ),
                if (_kind != TransactionKind.transfer) ...[
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: _categoryId,
                    decoration: _fieldDecoration(l10n.categoryLabel),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.categoryNone),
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
                ],
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event_outlined, size: 20),
                  label: Text(
                    l10n.transactionDateLabel(
                      DateFormat.yMMMd(l10n.localeName).format(_occurredAt),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _noteController,
                  decoration: _fieldDecoration(l10n.commonNote),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          AppPrimaryButton(
            label: l10n.commonSave,
            icon: Icons.save_rounded,
            expanded: true,
            onPressed: _save,
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) => InputDecoration(
    labelText: label,
    border: const OutlineInputBorder(borderRadius: appControlRadius),
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _occurredAt = picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final currencies = ref.read(currenciesProvider);
    final sourceDigits = digitsFor(currencies, _sourceCurrency);
    final targetDigits = digitsFor(currencies, _targetCurrency);
    final BigInt sourceMinor;
    try {
      sourceMinor = parseAmount(
        _amountController.text,
        sourceDigits,
        locale: l10n.localeName,
      );
    } on AmountParseException catch (error) {
      showLocalizedError(context, error, l10n);
      return;
    }
    if (sourceMinor <= BigInt.zero) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.errorAmountPositive)));
      return;
    }

    if (_sourceAccountId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.transactionSelectAccount)));
      return;
    }
    if (_kind == TransactionKind.transfer && _targetAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.transactionSelectTargetAccount)),
      );
      return;
    }

    Money? targetAmount;
    if (_kind == TransactionKind.transfer) {
      final BigInt targetMinor;
      try {
        targetMinor = parseAmount(
          _targetAmountController.text,
          targetDigits,
          locale: l10n.localeName,
        );
      } on AmountParseException catch (error) {
        showLocalizedError(context, error, l10n);
        return;
      }
      if (targetMinor <= BigInt.zero) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.errorAmountPositive)));
        return;
      }
      targetAmount = Money(targetMinor, _targetCurrency);
    }

    final unchanged = _isUnchangedEdit();
    final rateTargetCurrency = _kind == TransactionKind.transfer
        ? _targetCurrency
        : (_sourceAccountCurrency ?? _sourceCurrency);
    ExactRate? rate;
    if (unchanged &&
        _savedRate != null &&
        _savedRate!.fromCode == _sourceCurrency &&
        _savedRate!.toCode == rateTargetCurrency) {
      rate = _savedRate;
    } else if (_kind == TransactionKind.transfer &&
        _sourceCurrency != _targetCurrency) {
      rate = ExactRate(
        fromCode: _sourceCurrency,
        toCode: _targetCurrency,
        value:
            targetAmount!.minorAmount * BigInt.from(10).pow(9) ~/ sourceMinor,
        scale: 9,
      );
    }

    final spaceId =
        _spaceId ?? (await activeSpaceIdOrError(context, ref, l10n));
    if (spaceId == null || spaceId.isEmpty) return;

    final draft = TransactionDraft(
      kind: _kind,
      spaceId: spaceId,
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
    try {
      if (widget.transactionId == null) {
        await service.record(draft, kind: _kind);
      } else {
        await service.edit(widget.transactionId!, draft);
      }
    } catch (error) {
      if (mounted) showLocalizedError(context, error, l10n);
      return;
    }
    if (mounted) navigateBack(context);
  }

  bool _isUnchangedEdit() {
    return widget.transactionId != null &&
        _originalKind == _kind &&
        _originalSourceAccountId == _sourceAccountId &&
        _originalTargetAccountId == _targetAccountId &&
        _originalSourceText == _amountController.text &&
        (_kind != TransactionKind.transfer ||
            _originalTargetText == _targetAmountController.text);
  }

  Future<void> _delete() async {
    final id = widget.transactionId;
    if (id == null) return;
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(transactionServiceProvider).delete(id);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(localizedError(error, l10n))));
      }
      return;
    }
    if (mounted) navigateBack(context);
  }

  String _minorToString(BigInt minor, String code) {
    final digits = digitsFor(ref.read(currenciesProvider), code);
    final l10n = AppLocalizations.of(context);
    return formatMinor(
      minor,
      code,
      digits,
      locale: l10n.localeName,
    ).replaceAll(' $code', '').replaceAll(' ', '');
  }
}
