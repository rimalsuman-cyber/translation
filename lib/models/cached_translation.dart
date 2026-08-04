import 'language_detection.dart';
import 'translation_response.dart';
import 'translation_result.dart';

class CachedTranslation {
  const CachedTranslation({
    required this.cacheKey,
    required this.sourceTexts,
    required this.translatedTexts,
    required this.targetLanguageCode,
    required this.createdAt,
    this.sourceLanguageCode,
    this.detectedLanguageCode,
  });

  factory CachedTranslation.fromResponse({
    required String cacheKey,
    required List<String> sourceTexts,
    required TranslationResponse response,
    String? sourceLanguageCode,
  }) {
    return CachedTranslation(
      cacheKey: cacheKey,
      sourceTexts: sourceTexts,
      translatedTexts:
          response.results.map((result) => result.translatedText).toList(),
      targetLanguageCode: response.targetLanguageCode,
      sourceLanguageCode: sourceLanguageCode,
      detectedLanguageCode: response.detectedLanguage?.languageCode,
      createdAt: DateTime.now(),
    );
  }

  factory CachedTranslation.fromJson(Map<String, dynamic> json) {
    return CachedTranslation(
      cacheKey: json['cacheKey'] as String,
      sourceTexts: (json['sourceTexts'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(growable: false),
      translatedTexts: (json['translatedTexts'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(growable: false),
      targetLanguageCode: json['targetLanguageCode'] as String? ?? '',
      sourceLanguageCode: json['sourceLanguageCode'] as String?,
      detectedLanguageCode: json['detectedLanguageCode'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final String cacheKey;
  final List<String> sourceTexts;
  final List<String> translatedTexts;
  final String targetLanguageCode;
  final String? sourceLanguageCode;
  final String? detectedLanguageCode;
  final DateTime createdAt;

  TranslationResponse toResponse() {
    final results = <TranslationResult>[];
    for (var index = 0; index < translatedTexts.length; index += 1) {
      results.add(
        TranslationResult(
          sourceText: index < sourceTexts.length ? sourceTexts[index] : '',
          translatedText: translatedTexts[index],
          targetLanguageCode: targetLanguageCode,
          detectedSourceLanguageCode: detectedLanguageCode,
        ),
      );
    }

    return TranslationResponse(
      results: results,
      targetLanguageCode: targetLanguageCode,
      detectedLanguage: detectedLanguageCode == null
          ? null
          : LanguageDetection(
              languageCode: detectedLanguageCode!,
              confidence: 0,
              isReliable: true,
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cacheKey': cacheKey,
      'sourceTexts': sourceTexts,
      'translatedTexts': translatedTexts,
      'targetLanguageCode': targetLanguageCode,
      'sourceLanguageCode': sourceLanguageCode,
      'detectedLanguageCode': detectedLanguageCode,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
