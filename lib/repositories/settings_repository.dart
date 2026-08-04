import '../database/settings_database_service.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  const SettingsRepository(this._database);

  final SettingsDatabaseService _database;

  Future<AppSettings> load() {
    return _database.load();
  }

  Future<void> save(AppSettings settings) {
    return _database.save(settings);
  }
}
