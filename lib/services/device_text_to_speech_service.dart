import 'package:flutter_tts/flutter_tts.dart';

import '../core/errors/translation_exception.dart';
import '../models/text_to_speech_voice.dart';
import 'text_to_speech_service.dart';

class DeviceTextToSpeechService implements TextToSpeechService {
  DeviceTextToSpeechService({FlutterTts? tts}) : _tts = tts ?? FlutterTts() {
    _tts.awaitSpeakCompletion(true);
  }

  final FlutterTts _tts;

  @override
  Future<List<TextToSpeechVoice>> availableVoices() async {
    final voices = await _tts.getVoices;
    if (voices is! List) {
      return const [];
    }

    return voices
        .whereType<Map<dynamic, dynamic>>()
        .map(TextToSpeechVoice.fromJson)
        .where((voice) => voice.locale.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<bool> isLanguageInstalled(String languageCode) async {
    try {
      final result = await _tts.isLanguageInstalled(languageCode);
      return result == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> speak({
    required String text,
    required String languageCode,
    TextToSpeechVoice? voice,
    double speed = 0.5,
    double pitch = 1,
    double volume = 1,
  }) async {
    if (text.trim().isEmpty) {
      throw const TranslationException('There is no translated text to speak.');
    }

    final resolvedLanguageCode = voice?.locale ?? languageCode;
    await _tts.setLanguage(resolvedLanguageCode);
    await _tts.setSpeechRate(speed);
    await _tts.setPitch(pitch);
    await _tts.setVolume(volume);

    if (voice != null) {
      final voicePayload = <String, String>{
        if (voice.identifier != null) 'identifier': voice.identifier!,
        'name': voice.name,
        'locale': voice.locale,
      };
      await _tts.setVoice(voicePayload);
    }

    final result = await _tts.speak(text);
    if (!_isSuccessfulSpeakResult(result)) {
      throw const TranslationException('Unable to start text to speech.');
    }
  }

  bool _isSuccessfulSpeakResult(Object? result) {
    return result == null || result == true || result == 1 || result == '1';
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }

  @override
  Future<void> dispose() async {
    await _tts.stop();
  }
}
