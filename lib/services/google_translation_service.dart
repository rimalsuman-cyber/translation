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

class GoogleTranslationService implements TranslationService {
  GoogleTranslationService({
    http.Client? client,
    String? apiKey,
    this.maxAttempts = 3,
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? ApiConfig.googleTranslateApiKey;

  static final _baseUri = Uri.https(
    'translation.googleapis.com',
    '/language/translate/v2',
  );

  final http.Client _client;
  final String _apiKey;
  final int maxAttempts;

  @override
  Future<LanguageDetection> detectLanguage({required String text}) async {
    _ensureReady(text);

    final payload = await _postWithRetry(
      _baseUri.replace(path: '${_baseUri.path}/detect'),
      {'q': text},
    );
    final detections = payload['data']?['detections'] as List<dynamic>?;
    final firstGroup = detections?.firstOrNull as List<dynamic>?;
    final firstDetection = firstGroup?.firstOrNull as Map<String, dynamic>?;

    if (firstDetection == null) {
      throw const TranslationException('Google did not return a detection.');
    }

    return LanguageDetection.fromJson(firstDetection);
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
    _ensureApiKey();

    final body = <String, Object>{
      'q': cleanParagraphs,
      'target': targetLanguageCode,
      'format': 'text',
    };
    if (sourceLanguageCode != null && sourceLanguageCode.trim().isNotEmpty) {
      body['source'] = sourceLanguageCode;
    }

    final payload = await _postWithRetry(_baseUri, body);
    final translations = payload['data']?['translations'] as List<dynamic>?;
    if (translations == null) {
      throw const TranslationException('Google did not return translations.');
    }

    final results = <TranslationResult>[];
    for (var index = 0; index < translations.length; index += 1) {
      results.add(
        TranslationResult.fromJson(
          sourceText: cleanParagraphs[index],
          targetLanguageCode: targetLanguageCode,
          json: translations[index] as Map<String, dynamic>,
        ),
      );
    }

    LanguageDetection? detection;
    final detectedCode = results
        .map((result) => result.detectedSourceLanguageCode)
        .whereType<String>()
        .firstOrNull;
    if (detectedCode != null) {
      detection = LanguageDetection(
        languageCode: detectedCode,
        confidence: 0,
        isReliable: true,
      );
    }

    return TranslationResponse(
      results: results,
      targetLanguageCode: targetLanguageCode,
      detectedLanguage: detection,
    );
  }

  void _ensureReady(String text) {
    if (text.trim().isEmpty) {
      throw const TranslationException('Enter text to analyze.');
    }
    _ensureApiKey();
  }

  void _ensureApiKey() {
    if (_apiKey.trim().isEmpty) {
      throw const TranslationException(
        'Missing Google Translation API key. Start the app with '
        '--dart-define=GOOGLE_TRANSLATE_API_KEY.',
      );
    }
  }

  Future<Map<String, dynamic>> _postWithRetry(
    Uri uri,
    Map<String, Object> queryParameters,
  ) async {
    final requestUri = uri.replace(
      queryParameters: {
        ...queryParameters,
        'key': _apiKey,
      },
    );

    for (var attempt = 1; attempt <= maxAttempts; attempt += 1) {
      try {
        AppLogger.info('Translation request attempt $attempt');
        final response = await _client
            .post(
              requestUri,
              headers: {'Accept': 'application/json'},
            )
            .timeout(const Duration(seconds: 15));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return jsonDecode(response.body) as Map<String, dynamic>;
        }

        final message = _extractError(response.body) ??
            'Translation request failed with status ${response.statusCode}.';
        if (!_shouldRetry(response.statusCode) || attempt == maxAttempts) {
          throw TranslationException(
            message,
            statusCode: response.statusCode,
          );
        }
      } on TimeoutException {
        AppLogger.warning('Translation request timed out on attempt $attempt');
        if (attempt == maxAttempts) {
          throw const TranslationException('Translation request timed out.');
        }
      } on http.ClientException catch (error) {
        AppLogger.warning('Translation client error: ${error.message}');
        if (attempt == maxAttempts) {
          throw TranslationException(error.message);
        }
      }

      await Future<void>.delayed(_retryDelay(attempt));
    }

    throw const TranslationException('Translation request failed.');
  }

  bool _shouldRetry(int statusCode) {
    return statusCode == 408 || statusCode == 429 || statusCode >= 500;
  }

  Duration _retryDelay(int attempt) {
    final jitter = Random().nextInt(180);
    return Duration(milliseconds: 250 * attempt * attempt + jitter);
  }

  String? _extractError(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      return json['error']?['message'] as String?;
    } on FormatException {
      return null;
    }
  }
}
