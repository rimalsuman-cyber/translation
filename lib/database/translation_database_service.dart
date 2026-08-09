import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/translation_record.dart';
import 'hive_database.dart';

class TranslationDatabaseService {
  static const _boxName = 'translation_records';

  Future<Box<Map>> _box() async {
    await HiveDatabase.ensureInitialized();
    return Hive.openBox<Map>(_boxName);
  }

  Future<List<TranslationRecord>> records() async {
    final box = await _box();
    return box.values
        .map((value) => TranslationRecord.fromJson(Map<String, dynamic>.from(value)))
        .toList(growable: false);
  }

  Future<void> upsert(TranslationRecord record) async {
    final box = await _box();
    await box.put(record.id, record.toJson());
  }

  Future<void> delete(String id) async {
    final box = await _box();
    await box.delete(id);
  }

  Future<void> clearHistory() async {
    final box = await _box();
    await box.clear();
  }

  Future<String> exportJson() async {
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'records': (await records()).map((record) => record.toJson()).toList(),
    };
    final fileName =
        'polytranslate_export_${DateTime.now().millisecondsSinceEpoch}.json';
    final path = await FilePicker.saveFile(
      dialogTitle: 'Export PolyTranslate history',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: Uint8List.fromList(
        utf8.encode(const JsonEncoder.withIndent('  ').convert(payload)),
      ),
    );
    return path ?? fileName;
  }

  Future<int> importJson() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    final file = result?.files.single;
    if (file == null) {
      return 0;
    }

    final bytes = file.bytes;
    if (bytes == null) {
      throw const FormatException('Unable to read the selected import file.');
    }
    final contents = utf8.decode(bytes);
    final json = jsonDecode(contents) as Map<String, dynamic>;
    final recordsJson = json['records'] as List<dynamic>? ?? const [];
    final imported = recordsJson
        .whereType<Map>()
        .map((value) => TranslationRecord.fromJson(Map<String, dynamic>.from(value)))
        .toList(growable: false);

    final box = await _box();
    for (final record in imported) {
      await box.put(record.id, record.toJson());
    }
    return imported.length;
  }
}
