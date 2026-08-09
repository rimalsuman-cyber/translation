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

class DeepLTranslationService implements TranslationService {
  DeepLTranslationService({
    http.Client? client,
    String? apiKey,
    this.maxAttempts = 3,
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? ApiConfig.deeplApiKey;

  static final _translateUri = Uri.https(
    'api-free.deepl.com',
    '/v2/translate',
  );

  final http.Client _client;
  final String _apiKey;
  final int maxAttempts;

  @override
  Future<LanguageDetection> detectLanguage({required String text}) async {
    if (text.trim().isEmpty) {
      throw const TranslationException('Enter text to analyze.');
    }
    return const LanguageDetection(
      languageCode: 'auto',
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
    _ensureApiKey();

    final targetCode = _deeplTargetCode(targetLanguageCode);
    final sourceCode = _deeplSourceCode(sourceLanguageCode);
    final body = {
      'text': cleanParagraphs,
      'target_lang': targetCode,
      if (sourceCode != null) 'source_lang': sourceCode,
    };

    final payload = await _postWithRetry(body);
    final translations = payload['translations'] as List<dynamic>? ?? const [];
    if (translations.isEmpty) {
      throw const TranslationException('DeepL did not return translations.');
    }

    final results = <TranslationResult>[];
    String? detectedCode;
    for (var index = 0; index < translations.length; index += 1) {
      final item = Map<String, dynamic>.from(translations[index] as Map);
      detectedCode ??=
          (item['detected_source_language'] as String?)?.toLowerCase();
      results.add(
        TranslationResult(
          sourceText:
              index < cleanParagraphs.length ? cleanParagraphs[index] : '',
          translatedText: item['text'] as String? ?? '',
          targetLanguageCode: targetLanguageCode,
          detectedSourceLanguageCode: detectedCode,
          model: 'deepl-free',
        ),
      );
    }

    return TranslationResponse(
      results: results,
      targetLanguageCode: targetLanguageCode,
      detectedLanguage: detectedCode == null
          ? null
          : LanguageDetection(
              languageCode: detectedCode,
              confidence: 0,
              isReliable: true,
            ),
    );
  }

  void _ensureApiKey() {
    if (_apiKey.trim().isEmpty) {
      throw const TranslationException(
        'Missing DeepL API key. Start the app with '
        '--dart-define=TRANSLATION_PROVIDER=deepl '
        '--dart-define=DEEPL_API_KEY=<your-deepl-key>.',
      );
    }
  }

  Future<Map<String, dynamic>> _postWithRetry(Map<String, Object> body) async {
    for (var attempt = 1; attempt <= maxAttempts; attempt += 1) {
      try {
        AppLogger.info('DeepL request attempt $attempt');
        final response = await _client
            .post(
              _translateUri,
              headers: {
                'Accept': 'application/json',
                'Authorization': 'DeepL-Auth-Key $_apiKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 20));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return jsonDecode(response.body) as Map<String, dynamic>;
        }

        final message = _extractError(response.body) ??
            'DeepL request failed with status ${response.statusCode}.';
        if (!_shouldRetry(response.statusCode) || attempt == maxAttempts) {
          throw TranslationException(
            message,
            statusCode: response.statusCode,
          );
        }
      } on TimeoutException {
        AppLogger.warning('DeepL request timed out on attempt $attempt');
        if (attempt == maxAttempts) {
          throw const TranslationException('DeepL request timed out.');
        }
      } on http.ClientException catch (error) {
        AppLogger.warning('DeepL client error: ${error.message}');
        if (attempt == maxAttempts) {
          throw TranslationException(error.message);
        }
      }

      await Future<void>.delayed(_retryDelay(attempt));
    }

    throw const TranslationException('DeepL request failed.');
  }

  String _deeplTargetCode(String languageCode) {
    return switch (languageCode.trim().toLowerCase()) {
      'en' => 'EN-US',
      'pt' => 'PT-PT',
      'zh' => 'ZH',
      _ => languageCode.trim().toUpperCase(),
    };
  }

  String? _deeplSourceCode(String? languageCode) {
    final normalized = languageCode?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty || normalized == 'auto') {
      return null;
    }
    return switch (normalized) {
      'zh' => 'ZH',
      _ => normalized.toUpperCase(),
    };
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
      return json['message'] as String?;
    } on FormatException {
      return null;
    }
  }
}
