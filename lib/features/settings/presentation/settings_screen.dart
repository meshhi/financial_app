import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/locale/app_language.dart';
import '../../../shared/localization/error_labels.dart';
import '../domain/app_settings.dart';

/// Версия для блока «О приложении». Значение можно переопределить при сборке.
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _currency;
  ThemeModeSetting? _themeMode;
  AppLanguage? _language;
  bool _initialized = false;
  bool _saving = false;
  String? _saveError;

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);
    final currencies = ref.watch(currenciesProvider);
    final l10n = AppLocalizations.of(context);

    if (!_initialized && settingsAsync.hasValue) {
      final settings = settingsAsync.value!;
      _currency = settings.defaultCurrency;
      _themeMode = settings.themeMode;
      _language = settings.language;
      _initialized = true;
    }

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: settingsAsync.when(
        loading: () => const _SettingsSkeleton(),
        error: (error, stack) => Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: AppInlineError(
            message: l10n.settingsLoadError,
            details: localizedError(error, l10n),
            onRetry: () => ref.invalidate(settingsProvider),
          ),
        ),
        data: (_) => AppConstrainedListView(
          children: [
            AppSectionHeader(title: l10n.settingsGeneralSection),
            const SizedBox(height: AppSpacing.sm),
            _SettingsCard(
              icon: Icons.currency_exchange_rounded,
              title: l10n.settingsDefaultCurrencyLabel,
              value: _currency ?? l10n.commonEmptyValue,
              onTap: () => _pickCurrency(currencies, l10n),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.settingsThemeLabel,
                    style: AppTypography.caption.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppSegmentedControl<ThemeModeSetting>(
                    options: [
                      AppSegmentedOption(
                        value: ThemeModeSetting.system,
                        label: l10n.themeSystem,
                      ),
                      AppSegmentedOption(
                        value: ThemeModeSetting.light,
                        label: l10n.themeLight,
                      ),
                      AppSegmentedOption(
                        value: ThemeModeSetting.dark,
                        label: l10n.themeDark,
                      ),
                    ],
                    selected: _themeMode ?? ThemeModeSetting.system,
                    onChanged: (value) => setState(() => _themeMode = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.settingsLanguageLabel,
                    style: AppTypography.caption.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppSegmentedControl<AppLanguage>(
                    options: [
                      for (final language in AppLanguage.values)
                        AppSegmentedOption(
                          value: language,
                          label: language.label(l10n),
                        ),
                    ],
                    selected: _language ?? AppLanguage.system,
                    onChanged: _onLanguageChanged,
                  ),
                ],
              ),
            ),
            if (_saveError != null) ...[
              const SizedBox(height: AppSpacing.sm),
              AppInlineError(
                message: l10n.settingsSaveError,
                details: _saveError,
                compact: true,
                onRetry: _save,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              label: l10n.commonSave,
              expanded: true,
              icon: Icons.save_rounded,
              isLoading: _saving,
              onPressed: _save,
            ),
            const SizedBox(height: AppSpacing.section),
            AppSectionHeader(title: l10n.settingsDirectoriesSection),
            const SizedBox(height: AppSpacing.sm),
            _SettingsCard(
              icon: Icons.category_outlined,
              title: l10n.categoriesTitle,
              onTap: () => context.push('/categories'),
            ),
            const SizedBox(height: AppSpacing.xs),
            _SettingsCard(
              icon: Icons.calculate_outlined,
              title: l10n.budgetsTitle,
              onTap: () => context.push('/budgets'),
            ),
            const SizedBox(height: AppSpacing.xs),
            _SettingsCard(
              icon: Icons.event_repeat_outlined,
              title: l10n.recurringTitle,
              onTap: () => context.push('/recurring'),
            ),
            const SizedBox(height: AppSpacing.xs),
            _SettingsCard(
              icon: Icons.file_download_outlined,
              title: l10n.exportTitle,
              onTap: () => context.push('/export'),
            ),
            const SizedBox(height: AppSpacing.section),
            AppSectionHeader(title: l10n.settingsAboutSection),
            const SizedBox(height: AppSpacing.sm),
            _SettingsCard(
              icon: Icons.info_outline_rounded,
              title: l10n.settingsVersion,
              value: appVersion,
            ),
            const SizedBox(height: AppSpacing.xs),
            _SettingsCard(
              icon: Icons.gavel_outlined,
              title: l10n.settingsLicenses,
              value: l10n.settingsLicensesValue,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCurrency(
    AsyncValue<List<Currency>> currencies,
    AppLocalizations l10n,
  ) async {
    final items = currencies.value ?? const <Currency>[];
    final picked = await showAppSearchablePicker<String>(
      context,
      title: l10n.settingsDefaultCurrencyLabel,
      searchHint: l10n.commonSearch,
      options: items.map((currency) => currency.code).toList(),
      label: (code) =>
          items
              .where((currency) => currency.code == code)
              .map((currency) => '${currency.code} · ${currency.name}')
              .firstOrNull ??
          code,
      selected: _currency,
    );
    if (picked == null || !mounted) return;
    setState(() => _currency = picked);
  }

  Future<void> _onLanguageChanged(AppLanguage language) async {
    final previous = _language;
    setState(() => _language = language);
    final current = ref.read(settingsProvider).value;
    if (current == null) return;
    try {
      await ref
          .read(settingsRepositoryProvider)
          .save(current.copyWith(language: language));
      ref.invalidate(settingsProvider);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _language = previous;
        _saveError = localizedError(error, AppLocalizations.of(context));
      });
    }
  }

  Future<void> _save() async {
    final current = ref.read(settingsProvider).value;
    if (current == null) return;
    final previousCurrency = _currency;
    final previousTheme = _themeMode;
    final previousLanguage = _language;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref
          .read(settingsRepositoryProvider)
          .save(
            current.copyWith(
              defaultCurrency: _currency,
              themeMode: _themeMode,
              language: _language,
            ),
          );
      ref.invalidate(settingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).settingsSavedSnackbar),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _currency = previousCurrency;
          _themeMode = previousTheme;
          _language = previousLanguage;
          _saveError = localizedError(error, AppLocalizations.of(context));
        });
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      radius: AppRadii.medium,
      shadows: const [],
      onTap: onTap,
      child: Row(
        children: [
          AppIconContainer(
            icon: icon,
            color: colors.primaryDeep,
            size: 36,
            iconSize: 19,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body.copyWith(color: colors.textPrimary),
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                value!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: AppTypography.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
          if (onTap != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colors.textTertiary,
            ),
          ],
        ],
      ),
    );
  }
}

class _SettingsSkeleton extends StatelessWidget {
  const _SettingsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.screen),
      child: Column(
        children: [
          AppSkeleton(width: 120, height: 18),
          SizedBox(height: AppSpacing.md),
          AppSkeleton(height: 56, radius: AppRadii.medium),
          SizedBox(height: AppSpacing.sm),
          AppSkeleton(height: 72, radius: AppRadii.medium),
          SizedBox(height: AppSpacing.sm),
          AppSkeleton(height: 72, radius: AppRadii.medium),
          SizedBox(height: AppSpacing.md),
          AppSkeleton(height: 48, radius: AppRadii.medium),
        ],
      ),
    );
  }
}
