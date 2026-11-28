import '../../../app/locale/app_language.dart';
import '../../../core/database/app_database.dart';
import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<AppSettings> load() async {
    final rows = await _db.select(_db.settings).get();
    final values = {for (final row in rows) row.key: row.value};
    final spaces = await _db.select(_db.spaces).get();
    return AppSettings(
      defaultCurrency: values['defaultCurrency'] ?? 'RUB',
      themeMode:
          ThemeModeSetting.values.asNameMap()[values['themeMode']] ??
          ThemeModeSetting.system,
      locale: AppLanguageX.fromStorage(values['locale']).storageValue,
      activeSpaceId:
          values['activeSpaceId'] ?? (spaces.isEmpty ? null : spaces.first.id),
      accountsExpanded: values['accountsExpanded'] == 'true',
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _db.transaction(() async {
      await _write('defaultCurrency', settings.defaultCurrency);
      await _write('themeMode', settings.themeMode.name);
      await _write('locale', settings.locale);
      await _write('accountsExpanded', settings.accountsExpanded.toString());
      if (settings.activeSpaceId != null) {
        await _write('activeSpaceId', settings.activeSpaceId!);
      }
    });
  }

  Future<void> _write(String key, String value) async {
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );
  }
}
