import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../database/translation_cache_service.dart';
import '../models/cached_translation.dart';
import '../models/language_detection.dart';
import '../models/translation_response.dart';
import 'translation_repository.dart';

class CachedTranslationRepository implements TranslationRepository {
  CachedTranslationRepository(this._delegate, this._cache);

  final TranslationRepository _delegate;
  final TranslationCacheService _cache;
  final Map<String, Future<TranslationResponse>> _inFlight = {};

  @override
  Future<LanguageDetection> detectLanguage({required String text}) {
    return _delegate.detectLanguage(text: text);
  }

  @override
  Future<TranslationResponse> translateText({
    required String text,
    required String targetLanguageCode,
    String? sourceLanguageCode,
  }) {
    return translateParagraphs(
      paragraphs: [text],
      targetLanguageCode: targetLanguageCode,
      sourceLanguageCode: sourceLanguageCode,
    );
  }

  @override
  Future<TranslationResponse> translateParagraphs({
    required List<String> paragraphs,
    required String targetLanguageCode,
    String? sourceLanguageCode,
  }) async {
    final cleanParagraphs = paragraphs
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList(growable: false);
    final cacheKey = _cacheKey(
      cleanParagraphs,
      targetLanguageCode,
      sourceLanguageCode,
    );
    final cached = await _cache.get(cacheKey);
    if (cached != null) {
      return cached.toResponse();
    }

    final existing = _inFlight[cacheKey];
    if (existing != null) {
      return existing;
    }

    final request = _delegate
        .translateParagraphs(
          paragraphs: cleanParagraphs,
          targetLanguageCode: targetLanguageCode,
          sourceLanguageCode: sourceLanguageCode,
        )
        .then((response) async {
      await _cache.put(
        CachedTranslation.fromResponse(
          cacheKey: cacheKey,
          sourceTexts: cleanParagraphs,
          response: response,
          sourceLanguageCode: sourceLanguageCode,
        ),
      );
      return response;
    }).whenComplete(() => _inFlight.remove(cacheKey));
    _inFlight[cacheKey] = request;
    return request;
  }

  String _cacheKey(
    List<String> paragraphs,
    String targetLanguageCode,
    String? sourceLanguageCode,
  ) {
    final payload = jsonEncode({
      'q': paragraphs,
      'target': targetLanguageCode.trim().toLowerCase(),
      'source': sourceLanguageCode?.trim().toLowerCase() ?? 'auto',
    });
    return sha256.convert(utf8.encode(payload)).toString();
  }
}
