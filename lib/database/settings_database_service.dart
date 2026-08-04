import 'package:hive_flutter/hive_flutter.dart';

import '../models/app_settings.dart';
import 'hive_database.dart';

class SettingsDatabaseService {
  static const _boxName = 'app_settings';
  static const _settingsKey = 'settings';

  Future<Box<Map>> _box() async {
    await HiveDatabase.ensureInitialized();
    return Hive.openBox<Map>(_boxName);
  }

  Future<AppSettings> load() async {
    final box = await _box();
    final value = box.get(_settingsKey);
    if (value == null) {
      return AppSettings.defaults();
    }
    return AppSettings.fromJson(Map<String, dynamic>.from(value));
  }

  Future<void> save(AppSettings settings) async {
    final box = await _box();
    await box.put(_settingsKey, settings.toJson());
  }
}
