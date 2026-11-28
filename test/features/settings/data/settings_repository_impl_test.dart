import 'package:drift/native.dart';
import 'package:finance_app/core/database/app_database.dart';
import 'package:finance_app/features/settings/data/settings_repository_impl.dart';
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'некорректное значение themeMode в БД не ломает загрузку настроек',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      await db
          .into(db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(key: 'themeMode', value: 'bogus'),
          );

      final settings = await SettingsRepositoryImpl(db).load();
      expect(settings.themeMode, ThemeModeSetting.system);
    },
  );
}
