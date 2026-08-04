import '../database/translation_database_service.dart';
import '../database/translation_cache_service.dart';
import '../models/translation_record.dart';

class TranslationMemoryRepository {
  const TranslationMemoryRepository(
    this._database, {
    TranslationCacheService? cache,
  }) : _cache = cache;

  final TranslationDatabaseService _database;
  final TranslationCacheService? _cache;

  Future<List<TranslationRecord>> all() {
    return _database.records();
  }

  Future<void> save(TranslationRecord record) {
    return _database.upsert(record);
  }

  Future<void> delete(String id) {
    return _database.delete(id);
  }

  Future<void> clear() {
    return _database.clearHistory();
  }

  Future<void> clearCache() async {
    await _cache?.clear();
  }

  Future<String> exportJson() {
    return _database.exportJson();
  }

  Future<int> importJson() {
    return _database.importJson();
  }
}
