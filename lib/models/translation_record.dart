class TranslationRecord {
  const TranslationRecord({
    required this.id,
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguageCode,
    required this.targetLanguageCode,
    required this.createdAt,
    this.isFavorite = false,
    this.isPinned = false,
  });

  factory TranslationRecord.fromJson(Map<String, dynamic> json) {
    return TranslationRecord(
      id: json['id'] as String,
      sourceText: json['sourceText'] as String? ?? '',
      translatedText: json['translatedText'] as String? ?? '',
      sourceLanguageCode: json['sourceLanguageCode'] as String? ?? 'auto',
      targetLanguageCode: json['targetLanguageCode'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isFavorite: json['isFavorite'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
    );
  }

  final String id;
  final String sourceText;
  final String translatedText;
  final String sourceLanguageCode;
  final String targetLanguageCode;
  final DateTime createdAt;
  final bool isFavorite;
  final bool isPinned;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sourceText': sourceText,
      'translatedText': translatedText,
      'sourceLanguageCode': sourceLanguageCode,
      'targetLanguageCode': targetLanguageCode,
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite,
      'isPinned': isPinned,
    };
  }

  TranslationRecord copyWith({
    bool? isFavorite,
    bool? isPinned,
  }) {
    return TranslationRecord(
      id: id,
      sourceText: sourceText,
      translatedText: translatedText,
      sourceLanguageCode: sourceLanguageCode,
      targetLanguageCode: targetLanguageCode,
      createdAt: createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
      isPinned: isPinned ?? this.isPinned,
    );
  }
}
