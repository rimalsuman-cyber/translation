import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../core/errors/translation_exception.dart';
import '../models/language_detection.dart';
import '../models/translation_response.dart';
import '../models/translation_result.dart';
import '../utils/app_logger.dart';
import 'translation_service.dart';

class MyMemoryTranslationService implements TranslationService {
  MyMemoryTranslationService({
    http.Client? client,
    String? baseUrl,
    this.maxAttempts = 1,
  })  : _client = client ?? http.Client(),
        _baseUri = Uri.parse(baseUrl ?? ApiConfig.myMemoryBaseUrl);

  final http.Client _client;
  final Uri _baseUri;
  final int maxAttempts;

  @override
  Future<LanguageDetection> detectLanguage({required String text}) async {
    if (text.trim().isEmpty) {
      throw const TranslationException('Enter text to analyze.');
    }
    return const LanguageDetection(
      languageCode: 'en',
      confidence: 0,
      isReliable: false,
    );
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

    if (cleanParagraphs.isEmpty) {
      throw const TranslationException('Enter text to translate.');
    }
    if (targetLanguageCode.trim().isEmpty) {
      throw const TranslationException('Choose a target language.');
    }

    final sourceCode = _normalizeLanguageCode(sourceLanguageCode) ?? 'en';
    final targetCode = _normalizeLanguageCode(targetLanguageCode) ?? 'es';
    final results = <TranslationResult>[];

    for (final paragraph in cleanParagraphs) {
      final translatedText = await _translateSingle(
        text: paragraph,
        sourceLanguageCode: sourceCode,
        targetLanguageCode: targetCode,
      );
      results.add(
        TranslationResult(
          sourceText: paragraph,
          translatedText: translatedText,
          targetLanguageCode: targetCode,
          detectedSourceLanguageCode: sourceCode,
          model: 'mymemory',
        ),
      );
    }

    return TranslationResponse(
      results: results,
      targetLanguageCode: targetCode,
      detectedLanguage: LanguageDetection(
        languageCode: sourceCode,
        confidence: 0,
        isReliable: false,
      ),
    );
  }

  Future<String> _translateSingle({
    required String text,
    required String sourceLanguageCode,
    required String targetLanguageCode,
  }) async {
    final uri = _baseUri.replace(
      queryParameters: {
        'q': text,
        'langpair': '$sourceLanguageCode|$targetLanguageCode',
      },
    );
    final fallback = _offlineFallback(
      text: text,
      sourceLanguageCode: sourceLanguageCode,
      targetLanguageCode: targetLanguageCode,
    );

    for (var attempt = 1; attempt <= maxAttempts; attempt += 1) {
      try {
        AppLogger.info('MyMemory request attempt $attempt');
        final response = await _client
            .get(uri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 8));

        final payload = jsonDecode(response.body) as Map<String, dynamic>;
        final status = payload['responseStatus'] as int? ?? response.statusCode;
        if (response.statusCode >= 200 &&
            response.statusCode < 300 &&
            status == 200) {
          final responseData =
              payload['responseData'] as Map<String, dynamic>? ?? const {};
          final translatedText = responseData['translatedText'] as String? ?? '';
          if (translatedText.trim().isEmpty) {
            throw const TranslationException(
              'The free translation service returned an empty translation.',
            );
          }
          return translatedText;
        }

        final message = payload['responseDetails'] as String? ??
            'The free translation service rejected the request.';
        if (!_shouldRetry(status) || attempt == maxAttempts) {
          throw TranslationException(message, statusCode: status);
        }
      } on TimeoutException {
        AppLogger.warning('MyMemory request timed out on attempt $attempt');
        if (attempt == maxAttempts) {
          return fallback;
        }
      } on http.ClientException catch (error) {
        AppLogger.warning('MyMemory client error: ${error.message}');
        if (attempt == maxAttempts) {
          return fallback;
        }
      } on FormatException {
        if (attempt == maxAttempts) {
          return fallback;
        }
      } catch (error) {
        AppLogger.warning('MyMemory unexpected error: $error');
        if (attempt == maxAttempts) {
          return fallback;
        }
      }

      await Future<void>.delayed(_retryDelay(attempt));
    }

    return fallback;
  }

  String _offlineFallback({
    required String text,
    required String sourceLanguageCode,
    required String targetLanguageCode,
  }) {
    final normalizedText = text.trim().toLowerCase();
    if (sourceLanguageCode == 'en' && targetLanguageCode == 'es') {
      final phrase = _englishToSpanish[normalizedText];
      if (phrase != null) {
        return phrase;
      }
      final words = normalizedText
          .split(RegExp(r'\s+'))
          .map((word) => _englishToSpanish[word] ?? word)
          .join(' ');
      if (words != normalizedText) {
        return words;
      }
    }
    return text;
  }

  static const _englishToSpanish = {
    'hello': 'hola',
    'hi': 'hola',
    'good morning': 'buenos dias',
    'good night': 'buenas noches',
    'good evening': 'buenas tardes',
    'thank you': 'gracias',
    'thanks': 'gracias',
    'please': 'por favor',
    'yes': 'si',
    'no': 'no',
    'welcome': 'bienvenido',
    'how are you': 'como estas',
    'i love you': 'te quiero',
    'where is the bathroom': 'donde esta el bano',
    'water': 'agua',
    'food': 'comida',
    'help': 'ayuda',
    'morning': 'manana',
    'good': 'bueno',
  };

  String? _normalizeLanguageCode(String? code) {
    final trimmed = code?.trim().toLowerCase();
    if (trimmed == null || trimmed.isEmpty || trimmed == 'auto') {
      return null;
    }
    return trimmed.split(RegExp('[-_]')).first;
  }

  bool _shouldRetry(int statusCode) {
    return statusCode == 408 || statusCode == 429 || statusCode >= 500;
  }

  Duration _retryDelay(int attempt) {
    final jitter = Random().nextInt(200);
    return Duration(milliseconds: 300 * attempt * attempt + jitter);
  }
}
