import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../core/errors/translation_exception.dart';
import '../models/speech_recognition_locale.dart';
import 'speech_service.dart';

class DeviceSpeechService implements SpeechService {
  DeviceSpeechService({SpeechToText? speech}) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  bool _isInitialized = false;
  void Function(String error)? _onError;
  void Function(String status)? _onStatus;

  @override
  Future<List<SpeechRecognitionLocale>> availableLocales() async {
    await _initialize();
    final locales = await _speech.locales();
    return locales
        .map(
          (locale) => SpeechRecognitionLocale(
            id: locale.localeId,
            name: locale.name,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> startListening({
    required void Function(String recognizedText, bool isFinal) onResult,
    required void Function(String error) onError,
    required void Function(String status) onStatus,
    String? localeId,
  }) async {
    _onError = onError;
    _onStatus = onStatus;
    await _initialize();
    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        onResult(result.recognizedWords, result.finalResult);
      },
      localeId: localeId,
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
        cancelOnError: false,
      ),
    );
  }

  @override
  Future<void> pauseListening() async {
    await _speech.stop();
  }

  @override
  Future<void> resumeListening({
    required void Function(String recognizedText, bool isFinal) onResult,
    required void Function(String error) onError,
    required void Function(String status) onStatus,
    String? localeId,
  }) {
    return startListening(
      onResult: onResult,
      onError: onError,
      onStatus: onStatus,
      localeId: localeId,
    );
  }

  @override
  Future<void> stopListening() async {
    await _speech.stop();
    _onError = null;
    _onStatus = null;
  }

  @override
  Future<void> dispose() async {
    await stopListening();
  }

  Future<void> _initialize({
    void Function(String error)? onError,
    void Function(String status)? onStatus,
  }) async {
    _onError = onError ?? _onError;
    _onStatus = onStatus ?? _onStatus;
    if (_isInitialized) {
      return;
    }

    final isAvailable = await _speech.initialize(
      onError: (SpeechRecognitionError error) {
        _onError?.call(error.errorMsg);
      },
      onStatus: (status) => _onStatus?.call(status),
    );
    if (!isAvailable) {
      throw const TranslationException(
        'Speech recognition is unavailable or microphone permission was denied.',
      );
    }
    _isInitialized = true;
  }
}
