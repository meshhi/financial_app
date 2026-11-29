import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/navigation/back_navigation.dart';
import '../../../core/domain/account_role.dart';
import '../../../core/services/id_generator.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/app_labels.dart';
import '../../../shared/ui/user_feedback.dart';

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
    final l10n = AppLocalizations.of(context);

    if (!_initialized) {
      _initialized = true;
      _currency = settings.value?.defaultCurrency ?? 'RUB';
      _spaceId = settings.value?.activeSpaceId;
      _loadExisting();
    }

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(
          widget.accountId == null
              ? l10n.accountNewTitle
              : l10n.accountEditTitle,
        ),
      ),
      body: AppConstrainedListView(
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.commonName,
                    border: const OutlineInputBorder(
                      borderRadius: appControlRadius,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<AccountType>(
                  isExpanded: true,
                  initialValue: _type,
                  decoration: InputDecoration(
                    labelText: l10n.accountTypeLabel,
                    border: const OutlineInputBorder(
                      borderRadius: appControlRadius,
                    ),
                  ),
                  items: AccountType.values
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(l10n.accountType(type)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _type = value ?? _type),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _currency,
                  decoration: InputDecoration(
                    labelText: l10n.commonCurrency,
                    border: const OutlineInputBorder(
                      borderRadius: appControlRadius,
                    ),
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
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _type.role == AccountRole.liability
                        ? l10n.accountDebtAmountLabel
                        : l10n.accountInitialBalanceLabel,
                    border: const OutlineInputBorder(
                      borderRadius: appControlRadius,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    labelText: l10n.commonNote,
                    border: const OutlineInputBorder(
                      borderRadius: appControlRadius,
                    ),
                  ),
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

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.accountNameRequired)));
      return;
    }
    final digits = digitsFor(ref.read(currenciesProvider), _currency);
    final BigInt initial;
    try {
      initial = parseAmount(
        _amountController.text,
        digits,
        locale: l10n.localeName,
      );
    } on AmountParseException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message(l10n))));
      return;
    }
    final spaceId =
        _spaceId ?? (await activeSpaceIdOrError(context, ref, l10n));
    if (spaceId == null || spaceId.isEmpty) return;

    final now = DateTime.now().toUtc();
    final account = Account(
      id: widget.accountId ?? const IdGenerator().next(),
      spaceId: spaceId,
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
    try {
      await ref.read(accountRepositoryProvider).upsert(account);
    } catch (error) {
      if (mounted) showLocalizedError(context, error, l10n);
      return;
    }
    if (mounted) navigateBack(context);
  }

  String _minorToString(BigInt minor, int digits) {
    if (digits == 0) return minor.toString();
    final negative = minor.isNegative;
    final raw = minor.abs().toString().padLeft(digits + 1, '0');
    return '${negative ? '-' : ''}${raw.substring(0, raw.length - digits)}.${raw.substring(raw.length - digits)}';
  }
}
