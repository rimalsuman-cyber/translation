import '../models/speech_recognition_locale.dart';

abstract interface class SpeechService {
  Future<List<SpeechRecognitionLocale>> availableLocales();

  Future<void> startListening({
    required void Function(String recognizedText, bool isFinal) onResult,
    required void Function(String error) onError,
    required void Function(String status) onStatus,
    String? localeId,
  });

  Future<void> pauseListening();

  Future<void> resumeListening({
    required void Function(String recognizedText, bool isFinal) onResult,
    required void Function(String error) onError,
    required void Function(String status) onStatus,
    String? localeId,
  });

  Future<void> stopListening();

  Future<void> dispose();
}
