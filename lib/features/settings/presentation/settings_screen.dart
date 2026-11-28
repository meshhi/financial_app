import 'package:finance_app/features/currencies/currencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../domain/app_settings.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _currency;
  ThemeModeSetting? _themeMode;
  String? _locale;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);
    final currencies = ref.watch(currenciesProvider);

    if (!_initialized && settingsAsync.hasValue) {
      final settings = settingsAsync.value!;
      _currency = settings.defaultCurrency;
      _themeMode = settings.themeMode;
      _locale = settings.locale;
      _initialized = true;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Основное', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            decoration: const InputDecoration(
              labelText: 'Валюта по умолчанию',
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
            onChanged: (value) => setState(() => _currency = value),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ThemeModeSetting>(
            initialValue: _themeMode,
            decoration: const InputDecoration(
              labelText: 'Тема',
              border: OutlineInputBorder(),
            ),
            items: ThemeModeSetting.values
                .map(
                  (mode) =>
                      DropdownMenuItem(value: mode, child: Text(mode.label)),
                )
                .toList(),
            onChanged: (value) => setState(() => _themeMode = value),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _locale,
            decoration: const InputDecoration(
              labelText: 'Язык',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'ru', child: Text('Русский')),
              DropdownMenuItem(value: 'en', child: Text('English')),
            ],
            onChanged: (value) => setState(() => _locale = value),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Сохранить')),
          const SizedBox(height: 24),
          Text('Справочники', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Категории'),
            onTap: () => context.go('/categories'),
          ),
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: const Text('Бюджеты'),
            onTap: () => context.go('/budgets'),
          ),
          ListTile(
            leading: const Icon(Icons.event_repeat_outlined),
            title: const Text('Регулярные операции'),
            onTap: () => context.go('/recurring'),
          ),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Экспорт данных'),
            onTap: () => context.go('/export'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final current = ref.read(settingsProvider).value;
    if (current == null) return;
    final updated = current.copyWith(
      defaultCurrency: _currency,
      themeMode: _themeMode,
      locale: _locale,
    );
    await ref.read(settingsRepositoryProvider).save(updated);
    ref.invalidate(settingsProvider);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Настройки сохранены')));
    }
  }
}
