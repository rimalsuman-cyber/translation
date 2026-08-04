import '../models/text_to_speech_voice.dart';

abstract interface class TextToSpeechService {
  Future<List<TextToSpeechVoice>> availableVoices();

  Future<bool> isLanguageInstalled(String languageCode);

  Future<void> speak({
    required String text,
    required String languageCode,
    TextToSpeechVoice? voice,
    double speed,
    double pitch,
    double volume,
  });

  Future<void> stop();

  Future<void> dispose();
}
