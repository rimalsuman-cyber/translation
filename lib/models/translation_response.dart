import 'language_detection.dart';
import 'translation_result.dart';

class TranslationResponse {
  const TranslationResponse({
    required this.results,
    required this.targetLanguageCode,
    this.detectedLanguage,
  });

  final List<TranslationResult> results;
  final String targetLanguageCode;
  final LanguageDetection? detectedLanguage;

  String get translatedText {
    return results.map((result) => result.translatedText).join('\n\n');
  }
}
