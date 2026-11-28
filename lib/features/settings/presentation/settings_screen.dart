import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../app/locale/app_language.dart';
import '../../../shared/localization/app_labels.dart';
import '../domain/app_settings.dart';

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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.settingsGeneralSection,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            decoration: InputDecoration(
              labelText: l10n.settingsDefaultCurrencyLabel,
              border: const OutlineInputBorder(),
            ),
            items: (currencies.value ?? const [])
                .map(
                  (currency) => DropdownMenuItem(
                    value: currency.code,
                    child: Text(currency.code),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _currency = value),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ThemeModeSetting>(
            initialValue: _themeMode,
            decoration: InputDecoration(
              labelText: l10n.settingsThemeLabel,
              border: const OutlineInputBorder(),
            ),
            items: ThemeModeSetting.values
                .map(
                  (mode) => DropdownMenuItem(
                    value: mode,
                    child: Text(l10n.themeMode(mode)),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _themeMode = value),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<AppLanguage>(
            initialValue: _language,
            decoration: InputDecoration(
              labelText: l10n.settingsLanguageLabel,
              border: const OutlineInputBorder(),
            ),
            items: AppLanguage.values
                .map(
                  (language) => DropdownMenuItem(
                    value: language,
                    child: Text(language.label(l10n)),
                  ),
                )
                .toList(),
            onChanged: _onLanguageChanged,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
          const SizedBox(height: 24),
          Text(
            l10n.settingsDirectoriesSection,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l10n.categoriesTitle),
            onTap: () => context.go('/categories'),
          ),
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: Text(l10n.budgetsTitle),
            onTap: () => context.go('/budgets'),
          ),
          ListTile(
            leading: const Icon(Icons.event_repeat_outlined),
            title: Text(l10n.recurringTitle),
            onTap: () => context.go('/recurring'),
          ),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: Text(l10n.exportTitle),
            onTap: () => context.go('/export'),
          ),
        ],
      ),
    );
  }

  Future<void> _onLanguageChanged(AppLanguage? language) async {
    if (language == null) return;
    setState(() => _language = language);
    final current = ref.read(settingsProvider).value;
    if (current == null) return;
    await ref
        .read(settingsRepositoryProvider)
        .save(current.copyWith(language: language));
    ref.invalidate(settingsProvider);
  }

  Future<void> _save() async {
    final current = ref.read(settingsProvider).value;
    if (current == null) return;
    final updated = current.copyWith(
      defaultCurrency: _currency,
      themeMode: _themeMode,
      language: _language,
    );
    await ref.read(settingsRepositoryProvider).save(updated);
    ref.invalidate(settingsProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).settingsSavedSnackbar),
        ),
      );
    }
  }
}
