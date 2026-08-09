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

class LibreTranslationService implements TranslationService {
  LibreTranslationService({
    http.Client? client,
    String? baseUrl,
    String? apiKey,
    this.maxAttempts = 3,
  })  : _client = client ?? http.Client(),
        _baseUri = Uri.parse(baseUrl ?? ApiConfig.libreTranslateBaseUrl),
        _apiKey = apiKey ?? ApiConfig.libreTranslateApiKey;

  final http.Client _client;
  final Uri _baseUri;
  final String _apiKey;
  final int maxAttempts;

  @override
  Future<LanguageDetection> detectLanguage({required String text}) async {
    if (text.trim().isEmpty) {
      throw const TranslationException('Enter text to analyze.');
    }

    final payload = await _postWithRetry(
      _endpoint('/detect'),
      {'q': text},
    );
    if (payload is! List || payload.isEmpty) {
      throw const TranslationException(
        'The free translation service did not return a detection.',
      );
    }

    return LanguageDetection.fromJson(
      Map<String, dynamic>.from(payload.first as Map),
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

    final payload = await _postWithRetry(
      _endpoint('/translate'),
      {
        'q': cleanParagraphs,
        'source': sourceLanguageCode?.trim().isNotEmpty == true
            ? sourceLanguageCode!.trim()
            : 'auto',
        'target': targetLanguageCode,
        'format': 'text',
      },
    );
    if (payload is! Map) {
      throw const TranslationException(
        'The free translation service did not return translations.',
      );
    }

    final data = Map<String, dynamic>.from(payload);
    final translatedTexts = _translatedTexts(data['translatedText']);
    final detectedLanguage = _detectedLanguage(data['detectedLanguage']);
    final detectedCode = detectedLanguage?.languageCode;

    final results = <TranslationResult>[];
    for (var index = 0; index < translatedTexts.length; index += 1) {
      results.add(
        TranslationResult(
          sourceText: index < cleanParagraphs.length ? cleanParagraphs[index] : '',
          translatedText: translatedTexts[index],
          targetLanguageCode: targetLanguageCode,
          detectedSourceLanguageCode: detectedCode,
          model: 'libretranslate',
        ),
      );
    }

    return TranslationResponse(
      results: results,
      targetLanguageCode: targetLanguageCode,
      detectedLanguage: detectedLanguage,
    );
  }

  Uri _endpoint(String path) {
    final normalizedBasePath = _baseUri.path.endsWith('/')
        ? _baseUri.path.substring(0, _baseUri.path.length - 1)
        : _baseUri.path;
    return _baseUri.replace(path: '$normalizedBasePath$path');
  }

  Future<dynamic> _postWithRetry(Uri uri, Map<String, Object> body) async {
    final requestBody = {
      ...body,
      if (_apiKey.trim().isNotEmpty) 'api_key': _apiKey,
    };

    for (var attempt = 1; attempt <= maxAttempts; attempt += 1) {
      try {
        AppLogger.info('LibreTranslate request attempt $attempt');
        final response = await _client
            .post(
              uri,
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
              body: jsonEncode(requestBody),
            )
            .timeout(const Duration(seconds: 20));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return jsonDecode(response.body);
        }

        final message = _extractError(response.body) ??
            'Free translation request failed with status '
                '${response.statusCode}.';
        if (!_shouldRetry(response.statusCode) || attempt == maxAttempts) {
          throw TranslationException(
            message,
            statusCode: response.statusCode,
          );
        }
      } on TimeoutException {
        AppLogger.warning(
          'LibreTranslate request timed out on attempt $attempt',
        );
        if (attempt == maxAttempts) {
          throw const TranslationException(
            'The free translation request timed out.',
          );
        }
      } on http.ClientException catch (error) {
        AppLogger.warning('LibreTranslate client error: ${error.message}');
        if (attempt == maxAttempts) {
          throw TranslationException(error.message);
        }
      }

      await Future<void>.delayed(_retryDelay(attempt));
    }

    throw const TranslationException('The free translation request failed.');
  }

  List<String> _translatedTexts(Object? value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList(growable: false);
    }
    if (value is String) {
      return [value];
    }
    return const [];
  }

  LanguageDetection? _detectedLanguage(Object? value) {
    if (value is Map) {
      return LanguageDetection.fromJson(Map<String, dynamic>.from(value));
    }
    if (value is List && value.isNotEmpty && value.first is Map) {
      return LanguageDetection.fromJson(
        Map<String, dynamic>.from(value.first as Map),
      );
    }
    return null;
  }

  bool _shouldRetry(int statusCode) {
    return statusCode == 408 || statusCode == 429 || statusCode >= 500;
  }

  Duration _retryDelay(int attempt) {
    final jitter = Random().nextInt(200);
    return Duration(milliseconds: 300 * attempt * attempt + jitter);
  }

  String? _extractError(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      return json['error'] as String?;
    } on FormatException {
      return null;
    }
  }
}
