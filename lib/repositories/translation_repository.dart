import '../models/language_detection.dart';
import '../models/translation_response.dart';

abstract interface class TranslationRepository {
  Future<LanguageDetection> detectLanguage({required String text});

  Future<TranslationResponse> translateText({
    required String text,
    required String targetLanguageCode,
    String? sourceLanguageCode,
  });

  Future<TranslationResponse> translateParagraphs({
    required List<String> paragraphs,
    required String targetLanguageCode,
    String? sourceLanguageCode,
  });
}
