import '../models/language_detection.dart';
import '../models/translation_response.dart';
import '../services/translation_service.dart';
import 'translation_repository.dart';

class GoogleTranslationRepository implements TranslationRepository {
  const GoogleTranslationRepository(this._service);

  final TranslationService _service;

  @override
  Future<LanguageDetection> detectLanguage({required String text}) {
    return _service.detectLanguage(text: text);
  }

  @override
  Future<TranslationResponse> translateText({
    required String text,
    required String targetLanguageCode,
    String? sourceLanguageCode,
  }) {
    return _service.translateText(
      text: text,
      targetLanguageCode: targetLanguageCode,
      sourceLanguageCode: sourceLanguageCode,
    );
  }

  @override
  Future<TranslationResponse> translateParagraphs({
    required List<String> paragraphs,
    required String targetLanguageCode,
    String? sourceLanguageCode,
  }) {
    return _service.translateParagraphs(
      paragraphs: paragraphs,
      targetLanguageCode: targetLanguageCode,
      sourceLanguageCode: sourceLanguageCode,
    );
  }
}
