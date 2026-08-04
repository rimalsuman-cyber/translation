import 'package:hive_flutter/hive_flutter.dart';

class HiveDatabase {
  const HiveDatabase._();

  static bool _isInitialized = false;
  static Future<void>? _initializing;

  static Future<void> ensureInitialized() async {
    if (_isInitialized) {
      return;
    }
    final existing = _initializing;
    if (existing != null) {
      await existing;
      return;
    }
    try {
      _initializing = Hive.initFlutter();
      await _initializing;
      _isInitialized = true;
    } finally {
      _initializing = null;
    }
  }
}
