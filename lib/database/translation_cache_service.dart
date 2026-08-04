import 'package:hive_flutter/hive_flutter.dart';

import '../models/cached_translation.dart';
import 'hive_database.dart';

class TranslationCacheService {
  static const _boxName = 'translation_cache';
  static const maxEntries = 300;

  Future<Box<Map>> _box() async {
    await HiveDatabase.ensureInitialized();
    return Hive.openBox<Map>(_boxName);
  }

  Future<CachedTranslation?> get(String cacheKey) async {
    final box = await _box();
    final value = box.get(cacheKey);
    if (value == null) {
      return null;
    }
    return CachedTranslation.fromJson(Map<String, dynamic>.from(value));
  }

  Future<void> put(CachedTranslation translation) async {
    final box = await _box();
    await box.put(translation.cacheKey, translation.toJson());
    await _trim(box);
  }

  Future<void> clear() async {
    final box = await _box();
    await box.clear();
  }

  Future<void> _trim(Box<Map> box) async {
    if (box.length <= maxEntries) {
      return;
    }
    final entries = box.toMap().entries.toList()
      ..sort((a, b) {
        final aRecord =
            CachedTranslation.fromJson(Map<String, dynamic>.from(a.value));
        final bRecord =
            CachedTranslation.fromJson(Map<String, dynamic>.from(b.value));
        return aRecord.createdAt.compareTo(bRecord.createdAt);
      });
    final overflow = entries.length - maxEntries;
    for (final entry in entries.take(overflow)) {
      await box.delete(entry.key);
    }
  }
}
