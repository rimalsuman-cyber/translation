class TranslationResult {
  const TranslationResult({
    required this.sourceText,
    required this.translatedText,
    required this.targetLanguageCode,
    this.detectedSourceLanguageCode,
    this.model,
  });

  factory TranslationResult.fromJson({
    required String sourceText,
    required String targetLanguageCode,
    required Map<String, dynamic> json,
  }) {
    return TranslationResult(
      sourceText: sourceText,
      translatedText: json['translatedText'] as String? ?? '',
      targetLanguageCode: targetLanguageCode,
      detectedSourceLanguageCode: json['detectedSourceLanguage'] as String?,
      model: json['model'] as String?,
    );
  }

  final String sourceText;
  final String translatedText;
  final String targetLanguageCode;
  final String? detectedSourceLanguageCode;
  final String? model;
}
